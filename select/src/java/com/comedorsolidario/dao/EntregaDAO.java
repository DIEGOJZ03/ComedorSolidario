package com.comedorsolidario.dao;

import java.sql.*;
import java.util.*;
import java.math.BigDecimal;
import static com.comedorsolidario.dao.JdbcDAO.*;

/** Consulta y escritura de la recepción usando la conexión y transacciones existentes. */
public class EntregaDAO {
    public void aceptarAdministrador(int donacion,int usuario) throws SQLException {
        transaccion(c->{administrador(c,usuario);var d=fila(c,"SELECT estado,modalidad FROM donaciones WHERE id=? AND activo=TRUE FOR UPDATE",donacion);
            if(!"PENDIENTE".equals(d.get("estado")) || "RECOJO".equals(d.get("modalidad")))throw new IllegalArgumentException("Revisa el estado actual o coordina el recojo desde su módulo.");
            cambio(c,"UPDATE donaciones SET estado='ACEPTADA' WHERE id=?",donacion);evento(c,donacion,usuario,"ACEPTADA","Aporte evaluado por el administrador; recepción pendiente del comedor.");return null;});
    }
    public static Map<String,Object> actor(Connection c,int usuario) throws SQLException {
        return fila(c,"SELECT * FROM usuarios WHERE id=? AND estado='ACTIVO' FOR UPDATE",usuario);
    }
    public static void administrador(Connection c,int usuario) throws SQLException {
        if(!"ADMIN".equals(actor(c,usuario).get("rol")))throw new IllegalArgumentException("Se requiere administrador.");
    }
    public static void comedor(Connection c,int usuario,int comedor) throws SQLException {
        var u=actor(c,usuario);
        boolean exclusivo="COMEDOR".equals(u.get("rol")) && Objects.equals(u.get("comedor_id"),comedor);
        boolean responsable="DONADOR".equals(u.get("rol")) && !filas(c,"SELECT id FROM comedores WHERE id=? AND responsable_id=? FOR UPDATE",comedor,usuario).isEmpty();
        if(!exclusivo && !responsable)
            throw new IllegalArgumentException("La operación no corresponde a tu comedor.");
        fila(c,"SELECT id FROM comedores WHERE id=? AND estado='ACTIVO' FOR UPDATE",comedor);
    }
    public static void evento(Connection c,int donacion,int actor,String estado,String motivo) throws SQLException {
        alta(c,"INSERT INTO historial_donacion(donacion_id,administrador_id,estado,motivo) VALUES(?,?,?,?)",donacion,actor,estado,motivo);
    }
    public List<Map<String,Object>> donaciones(int usuario) throws SQLException {
        return donaciones(usuario,false);
    }
    private record Ambito(String sql,Object[] parametros) {}
    /** La ruta del comedor usa su ámbito explícito; el panel DONADOR siempre conserva sus propios aportes. */
    private Ambito ambito(Connection c,int usuario,boolean gestionComedor) throws SQLException {
        var u=actor(c,usuario);
        if("COMEDOR".equals(u.get("rol")) || gestionComedor) {
            Integer cid="COMEDOR".equals(u.get("rol")) ? (Integer)u.get("comedor_id") : null;
            if(cid==null && "DONADOR".equals(u.get("rol"))) {
                var asignados=filas(c,"SELECT id FROM comedores WHERE responsable_id=? AND estado='ACTIVO'",usuario);
                if(!asignados.isEmpty())cid=((Number)asignados.get(0).get("id")).intValue();
            }
            if(cid==null)throw new IllegalArgumentException("No tienes un comedor asignado.");
            comedor(c,usuario,cid);
            return new Ambito("d.comedor_id=?",new Object[]{cid});
        }
        return switch((String)u.get("rol")) {
            case "ADMIN" -> new Ambito("1=1",new Object[0]);
            case "DONADOR" -> new Ambito("d.donante_id=?",new Object[]{usuario});
            default -> throw new IllegalArgumentException("Rol inválido.");
        };
    }
    public List<Map<String,Object>> donaciones(int usuario,boolean gestionComedor) throws SQLException {
        return transaccion(c->{
            var ambito=ambito(c,usuario,gestionComedor);String filtro=ambito.sql();Object[] args=ambito.parametros();
            return filas(c,"SELECT d.*,c.nombre comedor_nombre,u.nombre donador,s.estado estado_recojo,EXISTS(SELECT 1 FROM historial_donacion h WHERE h.donacion_id=d.id AND h.estado='EN_ACOPIO') ingreso_acopio,EXISTS(SELECT 1 FROM historial_donacion h WHERE h.donacion_id=d.id AND h.estado='EN_TRASLADO') salida_acopio,r.id recepcion_id,r.cantidad_recibida,r.resultado,r.constancia,r.observaciones recepcion_observaciones,r.fecha fecha_recepcion,ur.nombre receptor FROM donaciones d JOIN comedores c ON c.id=d.comedor_id JOIN usuarios u ON u.id=d.donante_id LEFT JOIN solicitudes_recojo s ON s.donacion_id=d.id LEFT JOIN recepciones_donacion r ON r.donacion_id=d.id LEFT JOIN usuarios ur ON ur.id=r.receptor_id WHERE "+filtro+" ORDER BY d.id DESC",args);
        });
    }
    public List<Map<String,Object>> eventos(int usuario) throws SQLException {
        return eventos(usuario,false);
    }
    public List<Map<String,Object>> eventos(int usuario,boolean gestionComedor) throws SQLException {
        return transaccion(c->{var ambito=ambito(c,usuario,gestionComedor);String filtro=ambito.sql();Object[] args=ambito.parametros();
            return filas(c,"SELECT h.*,u.nombre actor,u.rol FROM historial_donacion h JOIN donaciones d ON d.id=h.donacion_id JOIN usuarios u ON u.id=h.administrador_id WHERE "+filtro+" ORDER BY h.id DESC",args);});
    }
    public List<Map<String,Object>> incidencias(int usuario) throws SQLException {
        return incidencias(usuario,false);
    }
    public List<Map<String,Object>> incidencias(int usuario,boolean gestionComedor) throws SQLException {
        return transaccion(c->{var ambito=ambito(c,usuario,gestionComedor);String filtro=ambito.sql();Object[] args=ambito.parametros();
            return filas(c,"SELECT i.* FROM incidencias_entrega i JOIN donaciones d ON d.id=i.donacion_id WHERE "+filtro+" ORDER BY i.id DESC",args);});
    }
    public void decidir(int donacion,int usuario,boolean aceptar,String motivo) throws SQLException {
        transaccion(c->{var d=fila(c,"SELECT * FROM donaciones WHERE id=? AND activo=TRUE FOR UPDATE",donacion);
            comedor(c,usuario,((Number)d.get("comedor_id")).intValue());
            if(!"PENDIENTE".equals(d.get("estado")))throw new IllegalArgumentException("Solo se evalúan donaciones pendientes.");
            String estado=aceptar?"ACEPTADA":"RECHAZADA";
            cambio(c,"UPDATE donaciones SET estado=?,motivo=? WHERE id=?",estado,motivo,donacion);
            if(!aceptar)cambio(c,"UPDATE solicitudes_recojo SET estado='RECHAZADO',observaciones=? WHERE donacion_id=? AND estado='SOLICITADO'",motivo,donacion);
            evento(c,donacion,usuario,estado,motivo);return null;});
    }
    public void recepcion(int donacion,int usuario,BigDecimal recibida,String constancia,String observaciones) throws SQLException {
        transaccion(c->{var d=fila(c,"SELECT * FROM donaciones WHERE id=? AND activo=TRUE FOR UPDATE",donacion);
            comedor(c,usuario,((Number)d.get("comedor_id")).intValue());
            if(((Number)d.get("donante_id")).intValue()==usuario)
                throw new IllegalArgumentException("No puedes confirmar la entrega de tu propia donación. Otro encargado del comedor debe comprobar su recepción física.");
            if(!List.of("ACEPTADA","PROGRAMADA").contains(d.get("estado")))throw new IllegalArgumentException("La donación debe estar aceptada o programada y no tener recepción previa.");
            if("RECOJO".equals(d.get("modalidad"))) {
                var s=fila(c,"SELECT estado FROM solicitudes_recojo WHERE donacion_id=? FOR UPDATE",donacion);
                if(!"RECOGIDO".equals(s.get("estado")))throw new IllegalArgumentException("El administrador debe registrar primero el recojo físico.");
            }
            if("ACOPIO".equals(d.get("modalidad")) && filas(c,"SELECT id FROM historial_donacion WHERE donacion_id=? AND estado='EN_TRASLADO'",donacion).isEmpty())
                throw new IllegalArgumentException("Acopio debe registrar ingreso y salida hacia el comedor antes de confirmar recepción.");
            BigDecimal declarada=(BigDecimal)d.get("cantidad");
            if(recibida==null || recibida.signum()<=0 || recibida.scale()>2 || recibida.compareTo(declarada)>0)
                throw new IllegalArgumentException("La cantidad recibida debe ser mayor que cero y no superar lo declarado (hasta dos decimales).");
            if(constancia==null || constancia.isBlank() || constancia.length()>150 || observaciones==null || observaciones.isBlank() || observaciones.length()>1000)
                throw new IllegalArgumentException("Indica constancia y observaciones válidas de la recepción física.");
            boolean parcial=recibida.compareTo(declarada)<0;
            alta(c,"INSERT INTO recepciones_donacion(donacion_id,receptor_id,cantidad_declarada,cantidad_recibida,unidad,constancia,observaciones,resultado) VALUES(?,?,?,?,?,?,?,?)",donacion,usuario,declarada,recibida,d.get("unidad"),constancia,observaciones,parcial?"PARCIAL":"TOTAL");
            cambio(c,"UPDATE donaciones SET estado='ENTREGADA',fecha_entrega=CURRENT_TIMESTAMP,motivo=? WHERE id=?",observaciones,donacion);
            cambio(c,"UPDATE solicitudes_recojo SET estado='COMPLETADO',observaciones=? WHERE donacion_id=?",observaciones,donacion);
            evento(c,donacion,usuario,"ENTREGADA","Recepción "+(parcial?"PARCIAL":"TOTAL")+": "+recibida+" "+d.get("unidad")+". Constancia: "+constancia);
            if(parcial)alta(c,"INSERT INTO incidencias_entrega(donacion_id,reportado_por,detalle) VALUES(?,?,?)",donacion,usuario,"Recepción parcial: "+recibida+" de "+declarada+" "+d.get("unidad")+". Consulta las observaciones completas en la constancia.");
            return null;});
    }
    public void cancelar(int donacion,int usuario,String motivo) throws SQLException {
        transaccion(c->{var d=fila(c,"SELECT * FROM donaciones WHERE id=? AND activo=TRUE FOR UPDATE",donacion);
            var u=actor(c,usuario);
            if(!"DONADOR".equals(u.get("rol")) || ((Number)d.get("donante_id")).intValue()!=usuario)throw new IllegalArgumentException("La donación no pertenece a tu cuenta.");
            if(!List.of("PENDIENTE","ACEPTADA").contains(d.get("estado")) || !filas(c,"SELECT id FROM historial_donacion WHERE donacion_id=? AND estado IN ('EN_ACOPIO','EN_TRASLADO')",donacion).isEmpty())
                throw new IllegalArgumentException("Solo puedes cancelar antes de la programación o custodia física. Contacta al administrador.");
            cambio(c,"UPDATE donaciones SET estado='CANCELADA',motivo=? WHERE id=?",motivo,donacion);
            cambio(c,"UPDATE solicitudes_recojo SET estado='CANCELADO',observaciones=? WHERE donacion_id=? AND estado='SOLICITADO'",motivo,donacion);
            evento(c,donacion,usuario,"CANCELADA",motivo);return null;});
    }
    public void acopio(int donacion,int usuario,boolean salida,String motivo) throws SQLException {
        transaccion(c->{administrador(c,usuario);var d=fila(c,"SELECT * FROM donaciones WHERE id=? AND activo=TRUE FOR UPDATE",donacion);
            if(!"ACOPIO".equals(d.get("modalidad")) || !List.of("ACEPTADA","PROGRAMADA").contains(d.get("estado")))throw new IllegalArgumentException("Acepta primero una donación de acopio vigente.");
            String estado=salida?"EN_TRASLADO":"EN_ACOPIO";
            if(!filas(c,"SELECT id FROM historial_donacion WHERE donacion_id=? AND estado=?",donacion,estado).isEmpty())throw new IllegalArgumentException("Ese paso ya fue registrado.");
            if(salida && filas(c,"SELECT id FROM historial_donacion WHERE donacion_id=? AND estado='EN_ACOPIO'",donacion).isEmpty())throw new IllegalArgumentException("Registra primero el ingreso físico al acopio.");
            cambio(c,"UPDATE donaciones SET estado='PROGRAMADA' WHERE id=?",donacion);
            evento(c,donacion,usuario,estado,motivo);return null;});
    }
    public void incidencia(int donacion,int usuario,String detalle) throws SQLException {
        transaccion(c->{var d=fila(c,"SELECT comedor_id FROM donaciones WHERE id=? FOR UPDATE",donacion);comedor(c,usuario,((Number)d.get("comedor_id")).intValue());
            if(!filas(c,"SELECT id FROM incidencias_entrega WHERE donacion_id=? AND estado='ABIERTA'",donacion).isEmpty())throw new IllegalArgumentException("Ya existe una incidencia abierta. Espera su revisión.");
            alta(c,"INSERT INTO incidencias_entrega(donacion_id,reportado_por,detalle) VALUES(?,?,?)",donacion,usuario,detalle);evento(c,donacion,usuario,"INCIDENCIA",detalle);return null;});
    }
    public void resolver(int incidencia,int usuario,String resolucion) throws SQLException {
        transaccion(c->{administrador(c,usuario);var i=fila(c,"SELECT * FROM incidencias_entrega WHERE id=? AND estado='ABIERTA' FOR UPDATE",incidencia);
            cambio(c,"UPDATE incidencias_entrega SET estado='RESUELTA',resolucion=?,resuelto_por=?,fecha_resolucion=CURRENT_TIMESTAMP WHERE id=?",resolucion,usuario,incidencia);
            evento(c,((Number)i.get("donacion_id")).intValue(),usuario,"INCIDENCIA_RESUELTA",resolucion);return null;});
    }
}
