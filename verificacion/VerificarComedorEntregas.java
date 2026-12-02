import com.comedorsolidario.dao.*;
import com.comedorsolidario.model.*;
import com.comedorsolidario.service.logistica.LogisticaService;
import com.comedorsolidario.util.*;
import java.sql.*;
import java.nio.file.*;
import java.math.*;
import java.time.*;
import java.util.*;
import java.util.concurrent.*;
import java.net.*;
import java.net.http.*;
import java.util.regex.*;
import static com.comedorsolidario.dao.JdbcDAO.*;

/** Integración REAL. Solo MySQL desechable 3308 y Tomcat desechable 18080. */
class VerificarComedorEntregas {
 static int checks,admin,donador,comedor,otro,cuenta,otraCuenta;static String marca="t3"+System.nanoTime();
 static String clave="PruebaT3_2026!";static EntregaDAO entregas=new EntregaDAO();static LogisticaService log=new LogisticaService();
 static void check(boolean b,String label){if(!b)throw new AssertionError(label);System.out.println("OK "+(++checks)+" "+label);}
 interface Accion {void run() throws Exception;}
 static void rechaza(Accion a,String label)throws Exception {try{a.run();}catch(IllegalArgumentException e){check(true,label);return;}throw new AssertionError("Se permitió: "+label);}
 static void migrar(Connection c)throws Exception {
  for(String archivo:List.of("migracion_t3_comedor_entregas.sql","migracion_t3_responsables.sql")) {
   String sql=Files.readString(Path.of("database",archivo)).replaceAll("(?m)^\\s*--.*$","");
   try(Statement s=c.createStatement()){for(String q:sql.split(";"))if(!q.isBlank())s.execute(q);}
  }
 }
 static int nuevoComedor(String nombre)throws Exception {Comedor c=new Comedor();c.setNombre(nombre);c.setDescripcion("Fixture desechable");c.setDireccion("Calle prueba 123");c.setZona("Centro");c.setDistrito("San Isidro");c.setProvincia("Lima");c.setResponsable("Responsable prueba");c.setTelefono("999123456");c.setEstado("ACTIVO");new ComedorDAO().guardar(c);return c.getId();}
 static int usuario(String rol,Integer cid)throws Exception {
  return transaccion(c->alta(c,"INSERT INTO usuarios(nombre,apellido,email,password_hash,telefono,rol,estado,comedor_id) VALUES(?,?,?,?,?,?,'ACTIVO',?)",rol,marca,rol.toLowerCase()+marca+(cid==null?"":cid)+"@example.test",PasswordUtil.hash(clave),"999123456",rol,cid));
 }
 static Donacion donar(String modalidad)throws Exception {
  Donacion d=new Donacion();d.setDonanteId(donador);d.setComedorId(comedor);d.setTipo("ALIMENTOS");d.setUnidad("kg");d.setCantidad(new BigDecimal("3.00"));d.setDescripcion("Prueba "+marca);d.setModalidad(modalidad);
  if("ACOPIO".equals(modalidad))d.setPuntoAcopioId(transaccion(c->alta(c,"INSERT INTO puntos_acopio(nombre,direccion,provincia,distrito,zona,referencia,horarios,responsable,telefono) VALUES('Prueba','Calle 1','Lima','San Isidro','Centro','Puerta','9-12','Equipo','999123456')")));
  SolicitudRecojo s=null;if("RECOJO".equals(modalidad)){s=new SolicitudRecojo();s.setDireccion("Calle 1");s.setProvincia("Lima");s.setDistrito("San Isidro");s.setZona("Centro");s.setReferencia("Puerta");s.setFechaPreferida(LogisticaService.hoy().plusDays(1));s.setHorarioPreferido("9-12");s.setTelefono("999123456");}
  log.registrar(d,s);return d;
 }
 static String estado(int id)throws Exception{return new DonacionDAO().buscar(id).getEstado();}
 static int sid(int did)throws Exception {return transaccion(c->((Number)fila(c,"SELECT id FROM solicitudes_recojo WHERE donacion_id=?",did).get("id")).intValue());}
 static void recibir(int did,int receptor,String cantidad)throws Exception {entregas.recepcion(did,receptor,new BigDecimal(cantidad),"ACTA-"+marca,"Buen estado. Verificación física de prueba.");}
 static Necesidad necesidad(int cid){Necesidad n=new Necesidad();n.setComedorId(cid);n.setNombre("Necesidad "+marca);n.setDescripcion("Descripción prueba");n.setUnidad("kg");n.setCantidadNecesaria(new BigDecimal("2"));n.setPrioridad("ALTA");n.setEstado("ACTIVA");return n;}
 static HttpClient cliente(){return HttpClient.newBuilder().cookieHandler(new CookieManager()).followRedirects(HttpClient.Redirect.ALWAYS).build();}
 static HttpResponse<String> http(HttpClient c,String path,Map<String,String> data)throws Exception {
  var req=HttpRequest.newBuilder(URI.create("http://127.0.0.1:18080/ComedorSolidario"+path)).timeout(Duration.ofSeconds(30));
  if(data!=null){StringJoiner j=new StringJoiner("&");data.forEach((k,v)->j.add(URLEncoder.encode(k,java.nio.charset.StandardCharsets.UTF_8)+"="+URLEncoder.encode(v,java.nio.charset.StandardCharsets.UTF_8)));req.header("Content-Type","application/x-www-form-urlencoded").POST(HttpRequest.BodyPublishers.ofString(j.toString()));}
  return c.send(req.build(),HttpResponse.BodyHandlers.ofString());
 }
 static String csrf(String html){var m=Pattern.compile("name=\"csrf\" value=\"([^\"]+)\"").matcher(html);if(!m.find())throw new AssertionError("Falta token CSRF");return m.group(1);}
 static HttpClient login(int uid)throws Exception {var c=cliente();var h=http(c,"/login",null);String mail=new UsuarioDAO().buscar(uid).getEmail();var r=http(c,"/login",Map.of("csrf",csrf(h.body()),"email",mail,"password",clave));check(r.statusCode()==200 && !r.uri().getPath().endsWith("/login"),"Login real "+new UsuarioDAO().buscar(uid).getRol());return c;}
 public static void main(String[] args)throws Exception {
  if(!String.valueOf(System.getenv("CS_DB_URL")).startsWith("jdbc:mysql://127.0.0.1:3308/"))throw new IllegalStateException("Solo se permite la base desechable 127.0.0.1:3308.");
  try(Connection c=ConexionBD.getConnection()) {long antes=((Number)fila(c,"SELECT COUNT(*) n FROM donaciones").get("n")).longValue();migrar(c);migrar(c);check(antes==((Number)fila(c,"SELECT COUNT(*) n FROM donaciones").get("n")).longValue(),"Migración repetible conserva datos históricos");}
  admin=usuario("ADMIN",null);donador=usuario("DONADOR",null);comedor=nuevoComedor("Comedor "+marca);otro=nuevoComedor("Otro "+marca);cuenta=usuario("COMEDOR",comedor);otraCuenta=usuario("COMEDOR",otro);
  ConfiguracionDAO conf=new ConfiguracionDAO();conf.guardar(100,5,admin);
  rechaza(()->conf.guardar(1,2,admin),"Lote no supera límite activo");rechaza(()->conf.guardar(10,5,cuenta),"Comedor no configura");
  rechaza(()->conf.guardar(101,5,admin),"Configuración fuera de rango rechazada");
  Donacion d=donar("DIRECTA");
  rechaza(()->recibir(d.getId(),cuenta,"3"),"No se recibe un aporte pendiente");
  rechaza(()->entregas.decidir(d.getId(),otraCuenta,true,"Prueba"),"Comedor ajeno no acepta");
  entregas.decidir(d.getId(),cuenta,true,"Lo necesitamos");check("ACEPTADA".equals(estado(d.getId())),"Comedor acepta su aporte");
  rechaza(()->new DonacionDAO().avanzar(d.getId(),"ACEPTADA"),"Antiguo avance no permite entregar");
  rechaza(()->recibir(d.getId(),donador,"3"),"Donador no confirma su propia entrega");
  rechaza(()->recibir(d.getId(),admin,"3"),"Administrador no sustituye al receptor");
  rechaza(()->recibir(d.getId(),otraCuenta,"3"),"Comedor ajeno no confirma");
  rechaza(()->recibir(d.getId(),cuenta,"4"),"No se recibe más de lo ofrecido");rechaza(()->recibir(d.getId(),cuenta,"0"),"Cero recibido requiere incidencia");
  rechaza(()->entregas.recepcion(d.getId(),cuenta,BigDecimal.ONE,"","Nota"),"Constancia obligatoria");
  check("ACEPTADA".equals(estado(d.getId())),"Errores no avanzan el estado");
  recibir(d.getId(),cuenta,"3");check("ENTREGADA".equals(estado(d.getId())),"Recepción directa completa");
  rechaza(()->recibir(d.getId(),cuenta,"3"),"Recepción duplicada rechazada");
  check(entregas.donaciones(otraCuenta).isEmpty(),"Consulta comedor ajeno aislada");
  check(entregas.donaciones(donador).stream().anyMatch(x->"TOTAL".equals(x.get("resultado"))),"Donador ve su constancia TOTAL");
  Donacion parcial=donar("DIRECTA");entregas.decidir(parcial.getId(),cuenta,true,"Aceptada");recibir(parcial.getId(),cuenta,"2");
  var incidencias=entregas.incidencias(cuenta);check(!incidencias.isEmpty(),"Recepción parcial abre incidencia");int iid=((Number)incidencias.get(0).get("id")).intValue();
  rechaza(()->entregas.resolver(iid,donador,"No"),"Donador no resuelve incidencia");entregas.resolver(iid,admin,"Se verificó la diferencia con las partes");
  check("RESUELTA".equals(entregas.incidencias(cuenta).get(0).get("estado")),"ADMIN resuelve incidencia con trazabilidad");
  rechaza(()->entregas.resolver(iid,admin,"Otra vez"),"No se resuelve dos veces");
  Donacion r=donar("RECOJO");int sid=sid(r.getId());entregas.decidir(r.getId(),cuenta,true,"Aceptado");
  rechaza(()->recibir(r.getId(),cuenta,"3"),"Recojo requiere paso físico previo");
  log.recojo(sid,"programar",LogisticaService.hoy().plusDays(1),"9-12","Equipo prueba","Coordinado",admin);
  RutaRecojo ruta=new RutaRecojo();ruta.setFecha(LogisticaService.hoy().plusDays(1));ruta.setDistrito("San Isidro");ruta.setHorario("9-12");ruta.setResponsable("Equipo prueba");ruta.setObservaciones("Ruta de prueba");int rid=log.crearRuta(ruta);
  log.parada(rid,sid,1,false,false);log.estadoRuta(rid,"EN_PROCESO");check(true,"Ruta inicia con recojo programado del mismo responsable");
  rechaza(()->entregas.cancelar(r.getId(),donador,"Cambió mi disponibilidad"),"Donador no cancela un recojo programado");
  rechaza(()->log.recojo(sid,"recoger",null,"","","",admin),"Recojo físico exige referencia");
  log.recojo(sid,"recoger",null,"","","Cargo R1, Equipo prueba",admin);
  check(!"ENTREGADA".equals(estado(r.getId())),"Recogido no equivale a entregado");
  rechaza(()->log.estadoRuta(rid,"COMPLETADA"),"Ruta no se completa antes de recepción del comedor");
  rechaza(()->log.recojo(sid,"completar",null,"","","No permitido",admin),"Admin no completa recepción de recojo");
  recibir(r.getId(),cuenta,"3");check("COMPLETADO".equals(transaccion(c->fila(c,"SELECT estado FROM solicitudes_recojo WHERE id=?",sid)).get("estado")),"Recepción y recojo se cierran atómicamente");
  log.estadoRuta(rid,"COMPLETADA");check("COMPLETADA".equals(transaccion(c->fila(c,"SELECT estado FROM rutas_recojo WHERE id=?",rid)).get("estado")),"Ruta completa después de recepción confirmada");
  Donacion a=donar("ACOPIO");entregas.decidir(a.getId(),cuenta,true,"Aceptado");
  rechaza(()->entregas.acopio(a.getId(),admin,true,"Salida"),"Salida acopio requiere ingreso");
  rechaza(()->recibir(a.getId(),cuenta,"3"),"Acopio requiere custodia y traslado");
  entregas.acopio(a.getId(),admin,false,"Cargo ingreso A1");
  rechaza(()->entregas.acopio(a.getId(),admin,false,"Repetido"),"Ingreso acopio duplicado rechazado");
  rechaza(()->entregas.cancelar(a.getId(),donador,"No"),"No cancela donación bajo custodia");
  entregas.acopio(a.getId(),admin,true,"Salida A2 responsable Equipo");recibir(a.getId(),cuenta,"3");check("ENTREGADA".equals(estado(a.getId())),"Ciclo completo acopio");
  Donacion cancel=donar("RECOJO");entregas.cancelar(cancel.getId(),donador,"No tengo disponibilidad");check("CANCELADA".equals(estado(cancel.getId())),"Donador cancela antes de programación");
  check("CANCELADO".equals(transaccion(c->fila(c,"SELECT estado FROM solicitudes_recojo WHERE donacion_id=?",cancel.getId())).get("estado")),"Cancelación mantiene coherencia del recojo");
  Donacion rechazo=donar("DIRECTA");entregas.decidir(rechazo.getId(),cuenta,false,"Producto no requerido");check("RECHAZADA".equals(estado(rechazo.getId())),"Comedor rechaza con motivo");
  Donacion concurrente=donar("DIRECTA");entregas.decidir(concurrente.getId(),cuenta,true,"Aceptado");ExecutorService pool=Executors.newFixedThreadPool(2);
  try {Callable<Boolean> tarea=()->{try{recibir(concurrente.getId(),cuenta,"3");return true;}catch(IllegalArgumentException e){return false;}};
   var f1=pool.submit(tarea);var f2=pool.submit(tarea);check(f1.get() ^ f2.get(),"Dos recepciones concurrentes generan solo una constancia");
  } finally {pool.shutdownNow();}
  Necesidad n=necesidad(comedor);NecesidadDAO nd=new NecesidadDAO();nd.gestionarPropia(n,cuenta,"guardar");
  var lista=nd.listar(comedor,false);check(lista.size()==1,"Comedor registra y lista necesidad propia");n.setId(lista.get(0).getId());n.setNombre("Necesidad editada");nd.gestionarPropia(n,cuenta,"guardar");check("Necesidad editada".equals(nd.buscar(n.getId()).getNombre()),"Comedor edita necesidad");
  rechaza(()->nd.gestionarPropia(n,otraCuenta,"eliminar"),"Comedor ajeno no elimina necesidad");n.setEstado("INACTIVA");nd.gestionarPropia(n,cuenta,"estado");check("INACTIVA".equals(nd.buscar(n.getId()).getEstado()),"Comedor desactiva necesidad");
  nd.gestionarPropia(n,cuenta,"eliminar");check(nd.buscar(n.getId())==null,"Comedor elimina necesidad propia sin dependencias");
  Usuario nuevo=new Usuario();nuevo.setRol("COMEDOR");nuevo.setComedorId(comedor);nuevo.setNombre("Nuevo");nuevo.setApellido("Comedor");nuevo.setEmail("nuevo"+marca+"@example.test");nuevo.setTelefono("999123456");nuevo.setEstado("ACTIVO");nuevo.setPasswordHash(PasswordUtil.hash(clave));
  log.guardarDonador(nuevo,"Alta",admin);check("COMEDOR".equals(new UsuarioDAO().buscar(nuevo.getId()).getRol()),"ADMIN crea cuenta COMEDOR vinculada");
  nuevo.setComedorId(otro);rechaza(()->log.guardarDonador(nuevo,"Reasignar",admin),"Asignación histórica no se altera");nuevo.setComedorId(comedor);
  log.cuenta(nuevo.getId(),"INACTIVO","Cuenta de prueba finalizada",admin);check("INACTIVO".equals(new UsuarioDAO().buscar(nuevo.getId()).getEstado()),"ADMIN desactiva comedor con motivo");
  rechaza(()->new UsuarioDAO().eliminar(cuenta),"No se borra cuenta con recepciones relacionadas");
  conf.guardar(1,1,admin);Donacion abierta=donar("DIRECTA");rechaza(()->donar("DIRECTA"),"Límite configurable se aplica al DAO");entregas.cancelar(abierta.getId(),donador,"Prueba de cupo finalizada");conf.guardar(10,5,admin);
  if(args.length>0 && args[0].equals("http")) {
   var pub=cliente();check(http(pub,"/comedor/dashboard",null).uri().getPath().endsWith("/login"),"Anónimo no accede a comedor");
   var ac=login(admin);var dc=login(donador);var cc=login(cuenta);var oc=login(otraCuenta);
   for(String path:List.of("/admin/dashboard","/admin/usuarios","/admin/usuarios/formulario","/admin/usuarios/formulario?id="+cuenta,"/admin/configuracion","/admin/entregas","/admin/logistica/recojos","/admin/logistica/rutas","/admin/productos","/admin/comedores","/admin/necesidades","/admin/campanias","/admin/donaciones","/admin/logistica/puntos"))check(http(ac,path,null).statusCode()==200,"JSP real "+path);
   for(String path:List.of("/comedor/dashboard","/comedor/necesidades","/comedor/donaciones"))check(http(cc,path,null).statusCode()==200,"JSP real "+path);
   check(http(cc,"/admin/configuracion",null).statusCode()==403,"Comedor sin acceso ADMIN");check(http(dc,"/comedor/dashboard",null).statusCode()==403,"Donador sin acceso COMEDOR");check(http(cc,"/donante/seguimiento",null).statusCode()==403,"Comedor sin acceso DONADOR");
   check(http(dc,"/donante/seguimiento",null).body().contains("ACTA-"+marca),"Donador visualiza constancia persistida");
   check(!http(oc,"/comedor/donaciones",null).body().contains("ACTA-"+marca),"HTML no filtra datos de otro comedor");
   check(http(cc,"/comedor/donaciones",Map.of("id","1","accion","recibir","observaciones","Sin CSRF")).statusCode()==403,"POST sin CSRF bloqueado");
   Donacion desdeWeb=donar("DIRECTA");String tok=csrf(http(cc,"/comedor/donaciones",null).body());
   check(http(cc,"/comedor/donaciones",Map.of("csrf",tok,"id",""+desdeWeb.getId(),"accion","aceptar","observaciones","Evaluada desde formulario")).statusCode()==200,"Formulario comedor acepta");
   check(http(dc,"/donante/seguimiento",Map.of("csrf",csrf(http(dc,"/donante/seguimiento",null).body()),"id",""+desdeWeb.getId(),"accion","recibir","observaciones","Intento","cantidadRecibida","3","constancia","FALSA","confirmacionFisica","on")).statusCode()==403,"POST donador no confirma ni alterando acción");
   check(http(cc,"/comedor/donaciones",Map.of("csrf",tok,"id",""+desdeWeb.getId(),"accion","recibir","observaciones","Cargo recibido","cantidadRecibida","3","constancia","WEB-"+marca,"confirmacionFisica","on")).statusCode()==200 && "ENTREGADA".equals(estado(desdeWeb.getId())),"Formulario confirma recepción y persiste");
   check(http(cc,"/views/entregas/listar.jsp",null).statusCode()==404,"Vista no accesible directamente");
   String adminToken=csrf(http(ac,"/admin/configuracion",null).body());
   check(http(ac,"/admin/configuracion",Map.of("csrf",adminToken,"activas","8","lote","4")).statusCode()==200 && transaccion(c->ConfiguracionDAO.limite(c,"MAX_DONACIONES_ACTIVAS"))==8,"Formulario configuración guarda en MySQL");
   check(http(ac,"/admin/configuracion",Map.of("csrf",adminToken,"activas","1","lote","5")).statusCode()==400,"Formulario configuración rechaza límites incompatibles");
   conf.guardar(10,5,admin);
   Map<String,String> producto=new HashMap<>(Map.of("csrf",adminToken,"accion","guardar","id","0","nombre",marca,"descripcion","Producto CRUD","unidad","kg","estado","ACTIVO"));
   check(http(ac,"/admin/productos",producto).statusCode()==200,"Formulario registra producto preservado");
   int pid=transaccion(c->((Number)fila(c,"SELECT id FROM productos WHERE nombre=?",marca).get("id")).intValue());
   check(http(ac,"/admin/productos/detalle?id="+pid,null).body().contains("Producto CRUD"),"Producto se visualiza desde DAO");
   producto.put("id",""+pid);producto.put("descripcion","Producto actualizado");http(ac,"/admin/productos",producto);
   check("Producto actualizado".equals(new ProductoDAO().buscar(pid).getDescripcion()),"Formulario edita producto");
   http(ac,"/admin/productos",Map.of("csrf",adminToken,"accion","estado","id",""+pid,"estado","INACTIVO"));check("INACTIVO".equals(new ProductoDAO().buscar(pid).getEstado()),"Formulario desactiva producto");
   http(ac,"/admin/productos",Map.of("csrf",adminToken,"accion","eliminar","id",""+pid));check(new ProductoDAO().buscar(pid)==null,"Formulario elimina solo producto de prueba sin relaciones");
   Map<String,String> need=new HashMap<>(Map.of("csrf",tok,"accion","guardar","nombre","WEB-"+marca,"descripcion","Necesidad web","cantidadNecesaria","2","unidad","kg","prioridad","ALTA","estado","ACTIVA"));
   check(http(cc,"/comedor/necesidades",need).statusCode()==200,"Formulario comedor registra necesidad");
   int nid=new NecesidadDAO().listar(comedor,false).get(0).getId();need.put("id",""+nid);need.put("descripcion","Necesidad web editada");http(cc,"/comedor/necesidades",need);
   check("Necesidad web editada".equals(new NecesidadDAO().buscar(nid).getDescripcion()),"Formulario comedor edita necesidad");
   check(http(oc,"/comedor/necesidades?id="+nid,null).statusCode()==404,"Comedor ajeno no abre formulario de necesidad");
   http(cc,"/comedor/necesidades",Map.of("csrf",tok,"accion","estado","id",""+nid,"estado","INACTIVA"));check("INACTIVA".equals(new NecesidadDAO().buscar(nid).getEstado()),"Formulario comedor desactiva necesidad");
   http(cc,"/comedor/necesidades",Map.of("csrf",tok,"accion","eliminar","id",""+nid));check(new NecesidadDAO().buscar(nid)==null,"Formulario comedor elimina necesidad de prueba");
   Map<String,String> cuentaWeb=new HashMap<>(Map.of("csrf",adminToken,"accion","guardar","id","0","nombre","Cuenta WEB","apellido","Prueba","email","web"+marca+"@example.test","telefono","999123456","estado","ACTIVO","password",clave));cuentaWeb.put("confirmacion",clave);cuentaWeb.put("rol","COMEDOR");cuentaWeb.put("comedorId",""+comedor);
   check(http(ac,"/admin/usuarios",cuentaWeb).statusCode()==200 && "COMEDOR".equals(new UsuarioDAO().buscarEmail(cuentaWeb.get("email")).getRol()),"Formulario ADMIN crea COMEDOR");
   int wid=new UsuarioDAO().buscarEmail(cuentaWeb.get("email")).getId();cuentaWeb.put("id",""+wid);cuentaWeb.put("nombre","Cuenta editada");http(ac,"/admin/usuarios",cuentaWeb);
   check("Cuenta editada".equals(new UsuarioDAO().buscar(wid).getNombre()),"Formulario ADMIN edita COMEDOR");
   var wc=login(wid);http(ac,"/admin/usuarios",Map.of("csrf",adminToken,"accion","estado","id",""+wid,"estado","INACTIVO","motivo","Fin de pruebas"));
   check("INACTIVO".equals(new UsuarioDAO().buscar(wid).getEstado()),"Formulario ADMIN desactiva COMEDOR con motivo");
   check(http(wc,"/comedor/dashboard",null).uri().getPath().endsWith("/login"),"Sesión de cuenta desactivada pierde acceso inmediatamente");
   Donacion ajena=donar("DIRECTA");String ot=csrf(http(oc,"/comedor/donaciones",null).body());
   check(http(oc,"/comedor/donaciones",Map.of("csrf",ot,"id",""+ajena.getId(),"accion","aceptar","observaciones","Manipulado")).statusCode()==400 && "PENDIENTE".equals(estado(ajena.getId())),"ID manipulado no cambia donación de otro comedor");
   var dcPage=http(dc,"/donante/seguimiento",null);http(dc,"/donante/seguimiento",Map.of("csrf",csrf(dcPage.body()),"id",""+ajena.getId(),"accion","cancelar","observaciones","Cancelar desde formulario"));
   check("CANCELADA".equals(estado(ajena.getId())),"Donador cancela desde formulario propio");
   for(String path:List.of("/inicio","/comedores","/registro","/acopio/puntos"))check(http(pub,path,null).statusCode()==200,"Vista pública preservada "+path);
   for(String path:List.of("/donante/dashboard","/donante/perfil","/donante/donaciones/nueva","/donante/donaciones","/donante/logistica/recojos","/donante/logistica/historial"))check(http(dc,path,null).statusCode()==200,"Módulo DONADOR preservado "+path);
   String registroToken=csrf(http(pub,"/registro",null).body());String mail="public"+marca+"@example.test";
   var registro=new HashMap<>(Map.of("csrf",registroToken,"nombre","Registro","apellido","Público","email",mail,"telefono","999123456","password",clave,"confirmacion",clave));registro.put("rol","COMEDOR");registro.put("comedorId",""+comedor);
   check(http(pub,"/registro",registro).statusCode()==200 && "DONADOR".equals(new UsuarioDAO().buscarEmail(mail).getRol()),"Registro público no permite autoasignarse COMEDOR");
   verificarPortal(ac,dc,cc,oc,adminToken,tok,pub);
  }
  System.out.println("TOTAL: "+checks+" verificaciones satisfactorias. Base desechable 3308 exclusivamente.");
 }

 @SuppressWarnings("unchecked")
 static void verificarPortal(HttpClient ac,HttpClient dc,HttpClient cc,HttpClient oc,String adminToken,String tok,HttpClient pub)throws Exception {
  String altaAdmin=http(ac,"/admin/usuarios/formulario",null).body(),altaPublica=http(pub,"/registro",null).body();
  check(altaAdmin.contains("name=\"confirmacion\"") && altaPublica.contains("name=\"confirmacion\""),"Ambos formularios de alta muestran confirmación de contraseña");
  check(!http(ac,"/admin/usuarios/formulario?id="+cuenta,null).body().contains("name=\"confirmacion\""),"Editar una cuenta no exige crear contraseña nueva");
  Map<String,String> alta=new HashMap<>(Map.of("csrf",adminToken,"accion","guardar","nombre","Confirmación","apellido","Prueba","email","clave"+marca+"@example.test","telefono","999123456","estado","ACTIVO","rol","DONADOR","password",clave));
  check(http(ac,"/admin/usuarios",alta).statusCode()==400 && new UsuarioDAO().buscarEmail(alta.get("email"))==null,"ADMIN no crea cuenta sin repetir contraseña, incluso sin JavaScript");
  alta.put("confirmacion","OtraClave_2026!");
  check(http(ac,"/admin/usuarios",alta).statusCode()==400 && new UsuarioDAO().buscarEmail(alta.get("email"))==null,"ADMIN no crea cuenta con contraseñas distintas");
  alta.put("password","corta");alta.put("confirmacion","corta");
  check(http(ac,"/admin/usuarios",alta).statusCode()==400,"ADMIN rechaza contraseña de menos de ocho caracteres");
  alta.put("password",clave);alta.put("confirmacion",clave);
  check(http(ac,"/admin/usuarios",alta).statusCode()==200 && new UsuarioDAO().buscarEmail(alta.get("email"))!=null,"ADMIN crea cuenta con contraseñas coincidentes");
  Map<String,String> publico=new HashMap<>(alta);publico.put("csrf",csrf(altaPublica));publico.put("email","distintas"+marca+"@example.test");publico.put("confirmacion","NoCoincide_2026!");
  check(http(pub,"/registro",publico).statusCode()==400 && new UsuarioDAO().buscarEmail(publico.get("email"))==null,"Registro público tampoco permite contraseñas distintas");
  var panel=http(cc,"/comedor/dashboard",null);
  check(panel.statusCode()==200 && panel.body().contains("Avisos pendientes") && panel.body().contains("Gestión de mi comedor"),"Panel con avisos reales y barra propia del comedor");
  for(String path:List.of("/comedor/recepciones","/comedor/incidencias")) {
   var anterior=http(cc,path,null);
   check(anterior.statusCode()==200 && anterior.uri().getPath().endsWith("/comedor/donaciones"),"Acceso anterior integrado en Donaciones "+path);
   check(http(dc,path,null).statusCode()==403,"DONADOR no accede a "+path);
  }
  String sinRecepciones=http(oc,"/comedor/recepciones",null).body();
  check(sinRecepciones.contains("No hay donaciones en esta sección") && !sinRecepciones.contains("ACTA-"+marca),"Filtro de recibidas vacío no muestra datos de otro comedor");
  check(http(cc,"/comedor/donaciones?filtro=manipulado",null).statusCode()==400,"Filtros admiten únicamente categorías conocidas");
  Producto producto=new Producto();producto.setNombre("Catálogo "+marca);producto.setDescripcion("Producto de prueba");producto.setUnidad("litros");producto.setEstado("ACTIVO");new ProductoDAO().guardar(producto);
  int pid=new ProductoDAO().listarActivos().stream().filter(p->p.getNombre().equals(producto.getNombre())).findFirst().orElseThrow().getId();
  check(http(cc,"/comedor/necesidades",null).body().contains("value=\""+pid+"\""),"Necesidades de comedor reutilizan catálogo de donaciones");
  Map<String,String> need=new HashMap<>(Map.of("csrf",tok,"accion","guardar","productoId",""+pid,"nombre","Nombre manipulado","unidad","kg","descripcion","Catálogo desde el formulario","cantidadNecesaria","2.5","prioridad","ALTA","estado","ACTIVA"));
  check(http(cc,"/comedor/necesidades",need).statusCode()==200,"Comedor registra necesidad con producto existente");
  Necesidad n=new NecesidadDAO().listar(comedor,false).get(0);
  check(Objects.equals(n.getProductoId(),pid) && producto.getNombre().equals(n.getNombre()) && "litros".equals(n.getUnidad()),"DAO persiste producto_id y servidor usa nombre/unidad reales del catálogo");
  need.put("id",""+n.getId());need.put("cantidadNecesaria","2000");
  var error=http(cc,"/comedor/necesidades",need);
  check(error.statusCode()==400 && error.body().contains("formulario-necesidad") && error.body().contains("value=\"2000\""),"Cantidad inválida conserva formulario y datos para corregir");
  check(new NecesidadDAO().buscar(n.getId()).getCantidadNecesaria().compareTo(new BigDecimal("2.5"))==0,"Error de validación no modifica necesidad persistida");
  need.put("cantidadNecesaria","3");need.put("descripcion","Necesidad actualizada desde catálogo");
  check(http(cc,"/comedor/necesidades",need).statusCode()==200 && Objects.equals(new NecesidadDAO().buscar(n.getId()).getProductoId(),pid),"Edición conserva vínculo con producto del catálogo");
  var necesidadAjena=new HashMap<>(need);necesidadAjena.put("csrf",csrf(http(oc,"/comedor/necesidades",null).body()));
  check(http(oc,"/comedor/necesidades",necesidadAjena).statusCode()==400 && "Necesidad actualizada desde catálogo".equals(new NecesidadDAO().buscar(n.getId()).getDescripcion()),"Otro comedor no modifica una necesidad del catálogo");
  new ProductoDAO().cambiarEstado(pid,"INACTIVO");
  check(http(cc,"/comedor/necesidades",need).statusCode()==400,"Producto inactivo muestra error antes de guardar");
  new ProductoDAO().cambiarEstado(pid,"ACTIVO");
  Donacion pendiente=donar("DIRECTA");
  Donacion directa=donar("DIRECTA");entregas.decidir(directa.getId(),cuenta,true,"Aceptada para prueba UI");
  Donacion acopio=donar("ACOPIO");entregas.decidir(acopio.getId(),cuenta,true,"Aceptada para prueba UI");
  Donacion recojo=donar("RECOJO");entregas.decidir(recojo.getId(),cuenta,true,"Aceptada para prueba UI");
  var resumen=new com.comedorsolidario.service.ResumenEntregasService();
  java.util.function.Function<Integer,Map<String,Object>> buscar=ident->{try{return (Map<String,Object>)((List<?>)resumen.preparar(entregas.donaciones(cuenta),entregas.incidencias(cuenta)).get("entregas")).stream().map(x->(Map<String,Object>)x).filter(x->Objects.equals(x.get("id"),ident)).findFirst().orElseThrow();}catch(Exception e){throw new RuntimeException(e);}};
  check("revisar".equals(buscar.apply(pendiente.getId()).get("categoria")),"Oferta pendiente se presenta como Por revisar");
  check(Boolean.TRUE.equals(buscar.apply(directa.getId()).get("puedeRecibir")),"Entrega directa aceptada habilita formulario de recepción física");
  check(!Boolean.TRUE.equals(buscar.apply(acopio.getId()).get("puedeRecibir")),"Acopio sin salida oculta confirmación de recepción");
  check(!Boolean.TRUE.equals(buscar.apply(recojo.getId()).get("puedeRecibir")),"Recojo sin recoger oculta confirmación de recepción");
  var porRevisar=http(cc,"/comedor/donaciones?filtro=revisar",null).body();
  check(porRevisar.contains("href=\"/ComedorSolidario/comedor/donaciones?filtro=enCurso\"") && !porRevisar.contains("/views/entregas/listar.jsp?filtro="),"Enlaces renderizados de filtros apuntan al controlador, no a JSP interna");
  check(porRevisar.contains("action=\"/ComedorSolidario/comedor/donaciones\"") && !porRevisar.contains("action=\"/ComedorSolidario/views/"),"Formularios renderizados de entregas envían al controlador correcto");
  check(porRevisar.contains("id=\"donacion-"+pendiente.getId()+"\"") && !porRevisar.contains("id=\"donacion-"+directa.getId()+"\""),"Filtro Por revisar muestra únicamente ofertas pendientes");
  var coordinacion=http(cc,"/comedor/donaciones?filtro=espera",null).body();
  check(coordinacion.contains("id=\"donacion-"+acopio.getId()+"\"") && !coordinacion.contains("id=\"cantidad-"+acopio.getId()+"\""),"HTML de coordinación explica espera y no ofrece recepción prematura");
  entregas.acopio(acopio.getId(),admin,false,"Cargo de prueba UI");
  check(!Boolean.TRUE.equals(buscar.apply(acopio.getId()).get("puedeCancelar")),"Aporte bajo custodia no muestra cancelación al donador");
  entregas.acopio(acopio.getId(),admin,true,"Salida física de prueba UI");
  check(Boolean.TRUE.equals(buscar.apply(acopio.getId()).get("puedeRecibir")),"Salida física de acopio habilita recepción en el comedor");
  Donacion incumplida=donar("DIRECTA");log.cerrarDonacion(incumplida.getId(),"INCUMPLIDA","Aporte no entregado, prueba",admin);
  check("cerradas".equals(buscar.apply(incumplida.getId()).get("categoria")) && "Entrega incumplida".equals(buscar.apply(incumplida.getId()).get("etiquetaEstado")),"Entrega incumplida aparece cerrada y no como pendiente de coordinación");
  check(http(ac,"/admin/entregas",null).body().contains("href=\"/ComedorSolidario/admin/entregas?filtro=revisar\""),"Filtros ADMIN conservan su controlador");
  check(http(dc,"/donante/seguimiento",null).body().contains("action=\"/ComedorSolidario/donante/seguimiento\""),"Formulario DONADOR conserva su controlador");
  var nuevoResumen=(Map<String,Integer>)resumen.preparar(entregas.donaciones(cuenta),entregas.incidencias(cuenta)).get("resumenEntregas");
  int total=nuevoResumen.get("revisar")+nuevoResumen.get("espera")+nuevoResumen.get("recibir")+nuevoResumen.get("recibidas")+nuevoResumen.get("cerradas");
  check(total==nuevoResumen.get("todas"),"Indicadores agrupan cada donación una sola vez");
  check(http(cc,"/comedor/recepciones",null).body().contains("ACTA-"+marca),"Recepciones muestran constancias persistidas");
  var incidenciaPage=http(cc,"/comedor/donaciones",null).body();
  check(incidenciaPage.contains("Respuesta del administrador") && incidenciaPage.contains("class=\"donation-issues\"") && !incidenciaPage.contains("id=\"titulo-incidencias\""),"Problemas y respuestas aparecen dentro de cada donación");
  check(!panel.body().contains("¿Cómo recibo una donación?") && !panel.body().contains("Accesos del comedor"),"Panel conserva indicadores y avisos sin bloques redundantes");
  check(!panel.body().contains("href=\"/ComedorSolidario/comedor/recepciones\"") && !panel.body().contains("href=\"/ComedorSolidario/comedor/incidencias\""),"Navegación del comedor concentra recepciones y problemas en Donaciones");
  check(incidenciaPage.contains("¿Tuviste algún incidente?") && incidenciaPage.contains("incident-question"),"Cada donación permite reportar un incidente desde su acción roja");
  var aceptadas=http(cc,"/comedor/donaciones?filtro=enCurso",null).body();
  check(aceptadas.contains("id=\"donacion-"+directa.getId()+"\"") && aceptadas.contains("id=\"donacion-"+recojo.getId()+"\"") && !aceptadas.contains("id=\"donacion-"+pendiente.getId()+"\""),"Filtro Aceptadas reúne coordinación y recepción sin ofertas nuevas");
  String problemToken=csrf(incidenciaPage);
  check(http(cc,"/comedor/donaciones",Map.of("csrf",problemToken,"accion","incidencia","id",""+directa.getId(),"observaciones","No llegó el aporte de prueba")).statusCode()==200,"Problema reportado desde la misma donación");
  var conProblemas=http(cc,"/comedor/donaciones?filtro=problemas",null).body();
  check(conProblemas.contains("id=\"donacion-"+directa.getId()+"\"") && !conProblemas.contains("id=\"donacion-"+pendiente.getId()+"\""),"Filtro Con problemas muestra solo donaciones con revisión abierta");
  verificarBasicos(cc,tok);
  verificarFormularioDonacion(ac,dc,cc,adminToken,tok);
  Path fixture=Path.of("target","verificacion","portal-comedor-fixture.properties");Files.createDirectories(fixture.getParent());
  Files.writeString(fixture,"admin="+new UsuarioDAO().buscar(admin).getEmail()+"\ncomedor="+new UsuarioDAO().buscar(cuenta).getEmail()+"\npassword="+clave+"\nproducto="+pid+"\n",java.nio.charset.StandardCharsets.UTF_8);
 }

 static void verificarBasicos(HttpClient cc,String tok)throws Exception {
  var catalogo=new com.comedorsolidario.service.CatalogoNecesidadesService();
  var base=catalogo.listar(List.of());
  check(base.size()==18,"Listado de dieciocho productos básicos disponible sin insertar productos en MySQL");
  Producto inactivo=new Producto();inactivo.setId(999);inactivo.setNombre("Arroz");inactivo.setUnidad("kg");inactivo.setEstado("INACTIVO");
  check(catalogo.listar(List.of(inactivo)).stream().noneMatch(p->"Arroz".equals(p.get("nombre"))),"Listado de referencia respeta una baja administrativa de producto");
  Producto unidadErronea=new Producto();unidadErronea.setId(998);unidadErronea.setNombre("Azúcar");unidadErronea.setUnidad("litros");unidadErronea.setEstado("ACTIVO");
  check("kg".equals(catalogo.seleccionar("998",List.of(unidadErronea)).get("unidad")),"Azúcar usa kilos aunque una referencia tenga una unidad incorrecta");
  long cantidadProductos=transaccion(c->((Number)fila(c,"SELECT COUNT(*) n FROM productos").get("n")).longValue());
  String pagina=http(cc,"/comedor/necesidades",null).body();
  check(pagina.contains("Productos de primera necesidad") && pagina.contains("Quinua") && pagina.contains("Leche fresca"),"Formulario muestra el listado básico completo");
  check(cantidadProductos==transaccion(c->((Number)fila(c,"SELECT COUNT(*) n FROM productos").get("n")).longValue()),"Abrir necesidades no inserta ni modifica el catálogo MySQL");
  var opciones=catalogo.listar(new ProductoDAO().listarReferencias());
  for(var esperado:Map.of("Arroz","kg","Azúcar","kg","Agua potable envasada","litros","Aceite vegetal","litros","Quinua","kg").entrySet()) {
   var opcion=opciones.stream().filter(p->esperado.getKey().equals(p.get("nombre"))).findFirst().orElseThrow();
   var necesidadBase=new HashMap<>(Map.of("csrf",tok,"accion","guardar","productoId",(String)opcion.get("valor"),"descripcion","Referencia básica de prueba "+esperado.getKey(),"cantidadNecesaria","2","unidad","soles","prioridad","ALTA","estado","ACTIVA"));
   var respuesta=http(cc,"/comedor/necesidades",necesidadBase);
   Necesidad guardada=new NecesidadDAO().listar(comedor,false).get(0);
   check(respuesta.statusCode()==200 && esperado.getKey().equals(guardada.getNombre()) && esperado.getValue().equals(guardada.getUnidad()),"Nombre y unidad del servidor para "+esperado.getKey()+": "+esperado.getValue());
   check(Objects.equals(opcion.get("productoId"),guardada.getProductoId()),"Referencia de catálogo existente u opcional conservada para "+esperado.getKey());
  }
 }

 static void verificarFormularioDonacion(HttpClient ac,HttpClient dc,HttpClient cc,String adminToken,String tok)throws Exception {
  var pagina=http(dc,"/donante/donaciones/nueva",null);
  check(pagina.statusCode()==200 && pagina.body().contains("name=\"productoSeleccionado\""),"Interfaz DONADOR de registro de donacion abre con catalogo");
  int arroz=new ProductoDAO().listarActivos().stream().filter(p->"Arroz".equals(p.getNombre())).findFirst().orElseThrow().getId();
  int antes=new DonacionDAO().historial(donador).size();
  var datos=new HashMap<>(Map.of("csrf",csrf(pagina.body()),"comedorId",String.valueOf(comedor),"tipo","ALIMENTOS","productoSeleccionado",String.valueOf(arroz),"cantidad","1","unidad","kg","descripcion","Interfaz donacion "+marca,"modalidad","DIRECTA"));
  var alta=http(dc,"/donante/donaciones/nueva",datos);
  check(alta.statusCode()==200 && new DonacionDAO().historial(donador).size()==antes+1,"Formulario DONADOR registra donacion mediante su controlador y DAO");
  Donacion creada=new DonacionDAO().historial(donador).stream().filter(d->d.getDescripcion().contains("Interfaz donacion "+marca)).findFirst().orElseThrow();
  check("PENDIENTE".equals(creada.getEstado()) && "kg".equals(creada.getUnidad()),"Donacion de formulario persiste cantidad, unidad y estado inicial");
  check(http(cc,"/comedor/donaciones",Map.of("csrf",tok,"id",String.valueOf(creada.getId()),"accion","aceptar","observaciones","Aceptada desde interfaz de prueba")).statusCode()==200,"COMEDOR acepta la donacion registrada por el formulario DONADOR");
  check(http(cc,"/comedor/donaciones",Map.of("csrf",tok,"id",String.valueOf(creada.getId()),"accion","recibir","observaciones","Recepcion fisica de prueba","cantidadRecibida","1","constancia","INTERFAZ-"+marca,"confirmacionFisica","on")).statusCode()==200 && "ENTREGADA".equals(estado(creada.getId())),"Recepcion de formulario cierra la donacion nueva y guarda su constancia");
  check(http(dc,"/donante/seguimiento",null).body().contains("INTERFAZ-"+marca),"DONADOR consulta la constancia de su donacion creada desde interfaz");
  var registroAdmin=new HashMap<>(Map.of("csrf",adminToken,"accion","guardar","id","0","donanteId",String.valueOf(donador),"comedorId",String.valueOf(comedor),"tipo","ALIMENTOS","cantidad","1","unidad","kg","descripcion","Interfaz ADMIN "+marca));
  check(http(ac,"/admin/donaciones",registroAdmin).statusCode()==200 && new DonacionDAO().historial(donador).stream().anyMatch(d->("Interfaz ADMIN "+marca).equals(d.getDescripcion())),"Formulario ADMIN registra donacion sin error de DAO");
 }
}
