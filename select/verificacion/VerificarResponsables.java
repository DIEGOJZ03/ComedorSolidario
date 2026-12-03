import com.comedorsolidario.dao.*;
import com.comedorsolidario.model.*;
import com.comedorsolidario.util.*;
import java.net.http.*;
import java.nio.file.*;
import java.util.*;
import java.math.BigDecimal;
import static com.comedorsolidario.dao.JdbcDAO.*;

/** Reutiliza el arnés HTTP/JDBC existente. Ejecutar exclusivamente en MySQL 3308 y Tomcat 18080. */
class VerificarResponsables extends VerificarComedorEntregas {
    static Map<String,String> datosComedor(String token,int id,Integer responsable,String nombre) {
        var datos=new HashMap<String,String>();
        datos.put("csrf",token);datos.put("accion","guardar");datos.put("id",String.valueOf(id));
        datos.put("responsableId",responsable==null?"":String.valueOf(responsable));
        datos.put("nombre",nombre);datos.put("descripcion","Comedor para comprobar responsables");
        datos.put("direccion","Calle prueba 123");datos.put("zona","Centro");
        datos.put("provincia","Lima");datos.put("distrito","San Isidro");
        datos.put("telefono","999123456");datos.put("estado","ACTIVO");return datos;
    }
    static String selector(String html) {
        var m=java.util.regex.Pattern.compile("<select[^>]*name=\"responsableId\"[^>]*>[\\s\\S]*?</select>").matcher(html);
        if(!m.find())throw new AssertionError("Falta selector de responsable");return m.group();
    }
    public static void main(String[] args)throws Exception {
        if(!String.valueOf(System.getenv("CS_DB_URL")).startsWith("jdbc:mysql://127.0.0.1:3308/"))
            throw new IllegalStateException("Solo se permite la instancia desechable 3308.");
        try(var c=ConexionBD.getConnection()){migrar(c);migrar(c);}
        admin=usuario("ADMIN",null);donador=usuario("DONADOR",null);
        var ac=login(admin);var dc=login(donador);
        var pagina=http(ac,"/admin/comedores/formulario",null);
        check(pagina.statusCode()==200,"Formulario de comedor real compila en Tomcat");
        String tok=csrf(pagina.body()),select=selector(pagina.body());
        check(select.contains("value=\""+donador+"\"") && !select.contains("value=\""+admin+"\""),"Selector incluye donador y excluye ADMIN");
        check(!pagina.body().contains("name=\"responsable\"") && pagina.body().contains("data-responsable-correo"),"Responsable es una cuenta, con espacio para el correo y sin texto libre");
        check(!http(ac,"/admin/dashboard",null).body().contains("Todos los estados de donaciones vigentes"),"ADMIN ya no muestra el cuadro retirado");
        check(http(dc,"/comedor/dashboard",null).statusCode()==403,"Donador sin asignación no entra a comedor");
        check(http(dc,"/admin/comedores",datosComedor(csrf(http(dc,"/donante/dashboard",null).body()),0,donador,"Intento")).statusCode()==403,"Donador no puede autoasignarse responsable");
        check(http(ac,"/admin/comedores",datosComedor(tok,0,admin,"Inválido")).statusCode()==400,"POST manipulado no asigna ADMIN");
        check(http(ac,"/admin/comedores",datosComedor(tok,0,null,"Inválido")).statusCode()==400,"Nuevo comedor exige una cuenta responsable");
        String nombre="Responsables "+marca;
        check(http(ac,"/admin/comedores",datosComedor(tok,0,donador,nombre)).statusCode()==200,"ADMIN crea comedor con responsable existente");
        Comedor c=new ComedorDAO().listar(false,null,null,null).stream().filter(x->nombre.equals(x.getNombre())).findFirst().orElseThrow();comedor=c.getId();
        Usuario dual=new UsuarioDAO().buscar(donador);
        check(Objects.equals(c.getResponsableId(),donador) && dual.isEncargadoComedor() && Objects.equals(dual.getComedorGestionId(),comedor),"Relación de responsabilidad persistida en MySQL");
        check("DONADOR".equals(dual.getRol()) && dual.getComedorId()==null && PasswordUtil.verificar(clave,dual.getPasswordHash()),"Donador conserva rol original y contraseña");
        String panelDonador=http(dc,"/donante/dashboard",null).body();
        check(panelDonador.contains("Gestionar mi comedor") && panelDonador.contains("Mi panel"),"Sesión ya abierta recibe acceso combinado al refrescar");
        check(http(dc,"/comedor/dashboard",null).statusCode()==200 && http(dc,"/comedor/necesidades",null).statusCode()==200,"Responsable accede a panel y necesidades del comedor");
        check(!http(dc,"/donante/dashboard",null).body().contains("aria-label=\"Gestión de mi comedor\""),"Barra de gestión aparece solo dentro del comedor para el donador");
        check(http(dc,"/comedor/dashboard",null).body().contains("aria-label=\"Gestión de mi comedor\""),"Panel del comedor tiene su barra propia para acceso combinado");
        check(http(ac,"/admin/comedores/formulario?id="+comedor,null).body().contains("Correo de acceso: "+dual.getEmail()),"Correo de acceso seleccionado aparece debajo del responsable");
        check(http(ac,"/admin/comedores",datosComedor(tok,0,donador,"Duplicado")).statusCode()==400,"La misma persona no se asigna a dos comedores");
        otro=nuevoComedor("Ajeno "+marca);cuenta=usuario("COMEDOR",comedor);otraCuenta=usuario("COMEDOR",otro);
        check(http(ac,"/admin/comedores",datosComedor(tok,comedor,otraCuenta,nombre)).statusCode()==400,"Cuenta exclusiva de otro comedor no puede ser responsable aquí");
        check(Objects.equals(new ComedorDAO().buscar(comedor).getResponsableId(),donador),"Asignación inválida no cambia responsable anterior");
        var pub=cliente();String mail="responsablenuevo"+marca+"@example.test";
        var registro=new HashMap<>(Map.of("csrf",csrf(http(pub,"/registro",null).body()),"nombre","Responsable nuevo","apellido","Prueba","email",mail,"telefono","999123456","password",clave,"confirmacion",clave));
        check(http(pub,"/registro",registro).statusCode()==200,"Registro público real de un nuevo candidato");
        int nuevoId=new UsuarioDAO().buscarEmail(mail).getId();
        check(selector(http(ac,"/admin/comedores/formulario",null).body()).contains("value=\""+nuevoId+"\""),"Cuenta recién registrada aparece al abrir formulario");
        Donacion propia=donar("DIRECTA");entregas.decidir(propia.getId(),cuenta,true,"Aceptada");
        var datosRecepcion=new HashMap<>(Map.of("csrf",csrf(http(dc,"/comedor/donaciones",null).body()),"id",String.valueOf(propia.getId()),"accion","recibir","observaciones","Intento propio","cantidadRecibida","3","constancia","PROPIA","confirmacionFisica","on"));
        String propias=http(dc,"/comedor/donaciones",null).body();
        check(propias.contains("Otro encargado") && !propias.contains("id=\"cantidad-"+propia.getId()+"\""),"Tarjeta propia explica la restricción y oculta la recepción");
        check(http(dc,"/comedor/donaciones",datosRecepcion).statusCode()==400 && "ACEPTADA".equals(estado(propia.getId())),"Servidor bloquea recepción propia aunque se manipule el formulario");
        rechaza(()->recibir(propia.getId(),donador,"3"),"DAO también bloquea autoconfirmación del responsable donador");
        var cc=login(cuenta);recibir(propia.getId(),cuenta,"3");
        check("ENTREGADA".equals(estado(propia.getId())),"Otro encargado confirma físicamente la donación del responsable");
        Donacion ajena=new Donacion();ajena.setDonanteId(nuevoId);ajena.setComedorId(comedor);ajena.setTipo("ALIMENTOS");ajena.setUnidad("kg");ajena.setCantidad(new BigDecimal("3"));ajena.setDescripcion("Ajena "+marca);ajena.setModalidad("DIRECTA");log.registrar(ajena,null);
        check(entregas.donaciones(donador).stream().noneMatch(x->Objects.equals(x.get("id"),ajena.getId())),"Consulta DONADOR no revela aportes ajenos aunque sea responsable");
        check(entregas.donaciones(donador,true).stream().anyMatch(x->Objects.equals(x.get("id"),ajena.getId())),"Consulta explícita del comedor muestra donaciones destinadas a su comedor");
        check(!http(dc,"/donante/seguimiento",null).body().contains("Ajena "+marca) && http(dc,"/comedor/donaciones",null).body().contains("Ajena "+marca),"Ámbitos de los dos paneles se mantienen separados por HTTP");
        var acepta=new HashMap<>(Map.of("csrf",datosRecepcion.get("csrf"),"id",String.valueOf(ajena.getId()),"accion","aceptar","observaciones","Necesario para el comedor"));
        check(http(dc,"/comedor/donaciones",acepta).statusCode()==200 && "ACEPTADA".equals(estado(ajena.getId())),"Responsable donador acepta aporte de otra persona desde el comedor");
        datosRecepcion.put("id",String.valueOf(ajena.getId()));datosRecepcion.put("constancia","RESPONSABLE-"+marca);
        check(http(dc,"/comedor/donaciones",datosRecepcion).statusCode()==200 && "ENTREGADA".equals(estado(ajena.getId())),"Responsable donador recibe aporte ajeno con constancia");
        entregas.incidencia(ajena.getId(),donador,"Incidencia de prueba de acceso combinado");
        check(entregas.incidencias(donador).isEmpty() && !entregas.incidencias(donador,true).isEmpty(),"Incidencias se consultan con el ámbito correspondiente");
        check(entregas.eventos(donador).stream().noneMatch(x->Objects.equals(x.get("donacion_id"),ajena.getId())) && entregas.eventos(donador,true).stream().anyMatch(x->Objects.equals(x.get("donacion_id"),ajena.getId())),"Historial personal no revela eventos de aportes ajenos");
        var arroz=new com.comedorsolidario.service.CatalogoNecesidadesService().listar(new ProductoDAO().listarReferencias()).stream().filter(x->"Arroz".equals(x.get("nombre"))).findFirst().orElseThrow();
        var necesidadWeb=new HashMap<>(Map.of("csrf",csrf(http(dc,"/comedor/necesidades",null).body()),"accion","guardar","productoId",(String)arroz.get("valor"),"descripcion","Responsable HTTP "+marca,"cantidadNecesaria","2","prioridad","ALTA","estado","ACTIVA"));
        check(http(dc,"/comedor/necesidades",necesidadWeb).statusCode()==200,"Responsable DONADOR registra necesidad desde el formulario real");
        Necesidad creada=new NecesidadDAO().listar(comedor,false).stream().filter(x->("Responsable HTTP "+marca).equals(x.getDescripcion())).findFirst().orElseThrow();
        necesidadWeb.put("id",String.valueOf(creada.getId()));necesidadWeb.put("cantidadNecesaria","4");
        check(http(dc,"/comedor/necesidades",necesidadWeb).statusCode()==200 && new NecesidadDAO().buscar(creada.getId()).getCantidadNecesaria().compareTo(new BigDecimal("4"))==0,"Responsable edita su necesidad por HTTP y persiste en MySQL");
        necesidadWeb.put("accion","estado");necesidadWeb.put("estado","INACTIVA");
        check(http(dc,"/comedor/necesidades",necesidadWeb).statusCode()==200 && "INACTIVA".equals(new NecesidadDAO().buscar(creada.getId()).getEstado()),"Responsable desactiva necesidad desde su panel");
        necesidadWeb.put("accion","eliminar");
        check(http(dc,"/comedor/necesidades",necesidadWeb).statusCode()==200 && new NecesidadDAO().buscar(creada.getId())==null,"Responsable elimina su necesidad de prueba sin dependencias");
        check(http(ac,"/admin/usuarios",null).body().contains("También encargado del comedor"),"Listado de usuarios distingue al donador que también es encargado");
        Necesidad n=necesidad(comedor);new NecesidadDAO().gestionarPropia(n,donador,"guardar");
        check(new NecesidadDAO().listar(comedor,false).stream().anyMatch(x->x.getNombre().equals(n.getNombre())),"Responsable conserva CRUD de necesidades propias");
        Necesidad ajenaNecesidad=necesidad(otro);
        rechaza(()->new NecesidadDAO().gestionarPropia(ajenaNecesidad,donador,"guardar"),"Responsable no administra necesidades de otro comedor");
        Donacion otroAporte=new Donacion();otroAporte.setDonanteId(nuevoId);otroAporte.setComedorId(otro);otroAporte.setTipo("ALIMENTOS");otroAporte.setUnidad("kg");otroAporte.setCantidad(BigDecimal.ONE);otroAporte.setDescripcion("Fuera "+marca);otroAporte.setModalidad("DIRECTA");log.registrar(otroAporte,null);
        rechaza(()->entregas.decidir(otroAporte.getId(),donador,true,"Intento"),"Responsable no decide sobre donación de otro comedor");
        check(!http(dc,"/comedor/donaciones",null).body().contains("Fuera "+marca),"Panel no muestra donaciones de otros comedores");
        var exclusivo=http(cc,"/comedor/dashboard",null).body();
        check(!exclusivo.contains("href=\"/ComedorSolidario/donante/") && http(cc,"/donante/dashboard",null).statusCode()==403,"Cuenta exclusiva de encargado no ve ni accede a funciones DONADOR");
        check(http(ac,"/admin/usuarios/formulario",null).body().contains("Encargado del comedor (acceso exclusivo)") && http(ac,"/admin/usuarios/detalle?id="+cuenta,null).body().contains("Encargado del comedor"),"Nombre del rol actualizado en creación y consulta");
        check(http(dc,"/admin/usuarios",null).statusCode()==403,"Responsable no obtiene permisos de administrador");
        check(http(ac,"/admin/comedores",datosComedor(tok,comedor,nuevoId,nombre)).statusCode()==200,"Administrador reasigna responsable sin crear otra cuenta");
        check(http(dc,"/comedor/dashboard",null).statusCode()==403 && http(dc,"/donante/dashboard",null).statusCode()==200,"Reasignación retira acceso de comedor de la sesión anterior y conserva DONADOR");
        rechaza(()->entregas.donaciones(donador,true),"DAO rechaza acceso de gestión revocado");
        check(!http(dc,"/donante/dashboard",null).body().contains("Gestionar mi comedor"),"Enlace de gestión desaparece al retirar responsabilidad");
        var nc=login(nuevoId);check(http(nc,"/comedor/dashboard",null).statusCode()==200,"Nueva persona entra con su contraseña existente");
        new ComedorDAO().cambiarEstado(comedor,"INACTIVO");
        check(http(nc,"/comedor/dashboard",null).statusCode()==403 && http(nc,"/donante/dashboard",null).statusCode()==200,"Desactivar comedor retira gestión sin bloquear donaciones personales");
        new ComedorDAO().cambiarEstado(comedor,"ACTIVO");
        check(http(nc,"/comedor/dashboard",null).statusCode()==200,"Reactivar comedor recupera acceso válido");
        log.cuenta(nuevoId,"INACTIVO","Prueba",admin);
        check(http(nc,"/comedor/dashboard",null).uri().getPath().endsWith("/login"),"Cuenta inactiva pierde también su sesión de encargado");
        String formInactivo=http(ac,"/admin/comedores/formulario?id="+comedor,null).body();
        check(formInactivo.contains("value=\""+nuevoId+"\" data-email=\""+mail+"\" selected") && formInactivo.contains("cuenta inactiva"),"Edición conserva visible el responsable actual inactivo");
        check(http(ac,"/admin/comedores",datosComedor(tok,comedor,nuevoId,nombre)).statusCode()==200 && Objects.equals(new ComedorDAO().buscar(comedor).getResponsableId(),nuevoId),"Editar datos no retira silenciosamente al responsable inactivo");
        check(http(ac,"/admin/comedores",datosComedor(tok,otro,nuevoId,"Ajeno "+marca)).statusCode()==400,"No se asigna una cuenta inactiva a otro comedor");
        log.cuenta(nuevoId,"ACTIVO","Prueba",admin);
        check(http(ac,"/admin/comedores",datosComedor(tok,comedor,null,nombre)).statusCode()==200,"Administrador puede retirar responsabilidad conservando contacto histórico");
        check(new ComedorDAO().buscar(comedor).getResponsableId()==null && http(nc,"/comedor/dashboard",null).uri().getPath().endsWith("/login"),"Retirada conserva datos; sesión de cuenta antes desactivada requiere nuevo login");
        var nuevoLogin=login(nuevoId);check(http(nuevoLogin,"/comedor/dashboard",null).statusCode()==403 && http(nuevoLogin,"/donante/dashboard",null).statusCode()==200,"Sin responsabilidad solo queda acceso DONADOR");
        check(http(cc,"/comedor/dashboard",null).statusCode()==200,"Cuentas exclusivas previas conservan su acceso");
        // Deja un ejemplo solo en la instancia desechable para la comprobación visual.
        c=new ComedorDAO().buscar(comedor);c.setResponsableId(donador);new ComedorDAO().guardarConResponsable(c,admin);
        Path fixture=Path.of("target/verificacion/responsables-fixture.properties");Files.createDirectories(fixture.getParent());
        Files.writeString(fixture,"admin="+new UsuarioDAO().buscar(admin).getEmail()+"\ndonador="+dual.getEmail()+"\ncomedor="+new UsuarioDAO().buscar(cuenta).getEmail()+"\npassword="+clave+"\ncomedorId="+comedor+"\n");
        System.out.println("PRUEBAS RESPONSABLES COMPLETADAS: "+checks+" comprobaciones HTTP/DAO. Solo entorno desechable.");
    }
}
