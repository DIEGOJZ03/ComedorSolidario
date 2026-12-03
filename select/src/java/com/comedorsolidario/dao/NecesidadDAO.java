package com.comedorsolidario.dao;

import com.comedorsolidario.model.Necesidad;
import java.sql.*;
import java.util.*;

public class NecesidadDAO extends JdbcDAO {
    /** La propiedad se comprueba dentro de la misma transacción que modifica el registro. */
    public void gestionarPropia(Necesidad n,int usuario,String accion) throws SQLException {
        transaccion(c->{
            EntregaDAO.comedor(c,usuario,n.getComedorId());
            if(n.getId()!=0)fila(c,"SELECT id FROM necesidades WHERE id=? AND comedor_id=? FOR UPDATE",n.getId(),n.getComedorId());
            if("eliminar".equals(accion))cambio(c,"DELETE FROM necesidades WHERE id=? AND comedor_id=?",n.getId(),n.getComedorId());
            else if("estado".equals(accion))cambio(c,"UPDATE necesidades SET estado=? WHERE id=? AND comedor_id=?",n.getEstado(),n.getId(),n.getComedorId());
            else if("guardar".equals(accion)) {
                if(n.getId()==0)alta(c,"INSERT INTO necesidades(producto_id,comedor_id,nombre,descripcion,cantidad_necesaria,unidad,prioridad,estado) VALUES(?,?,?,?,?,?,?,?)",n.getProductoId(),n.getComedorId(),n.getNombre(),n.getDescripcion(),n.getCantidadNecesaria(),n.getUnidad(),n.getPrioridad(),n.getEstado());
                else cambio(c,"UPDATE necesidades SET producto_id=?,nombre=?,descripcion=?,cantidad_necesaria=?,unidad=?,prioridad=?,estado=? WHERE id=? AND comedor_id=?",n.getProductoId(),n.getNombre(),n.getDescripcion(),n.getCantidadNecesaria(),n.getUnidad(),n.getPrioridad(),n.getEstado(),n.getId(),n.getComedorId());
            }else throw new IllegalArgumentException("Acción inválida.");
            return null;
        });
    }
    /** Borrado físico; las claves foráneas impiden eliminar registros referenciados. */
    public void eliminar(int id) throws SQLException {
        eliminarRegistro("DELETE FROM necesidades WHERE id=?", id,
                "La necesidad tiene registros relacionados y no se puede eliminar. Puedes desactivarla.");
    }

    private static final String SELECT =
            "SELECT n.*,c.nombre AS comedor_nombre FROM necesidades n JOIN comedores c ON c.id=n.comedor_id";

    public List<Necesidad> listar(Integer comedorId, boolean activas) throws SQLException {
        String sql = SELECT + " WHERE 1=1";
        List<Object> parametros = new ArrayList<>();
        if (comedorId != null) {
            sql += " AND n.comedor_id=?";
            parametros.add(comedorId);
        }
        if (activas) sql += " AND n.estado='ACTIVA' AND c.estado='ACTIVO'";
        return consultar(
                sql + " ORDER BY FIELD(n.prioridad,'ALTA','MEDIA','BAJA'),n.id DESC",
                this::map,
                parametros.toArray());
    }

    public Necesidad buscar(int id) throws SQLException {
        List<Necesidad> lista = consultar(SELECT + " WHERE n.id=?", this::map, id);
        return lista.isEmpty() ? null : lista.get(0);
    }

    public void guardar(Necesidad n) throws SQLException {
        if (n.getId() == 0) {
            ejecutar(
                    "INSERT INTO necesidades(producto_id,comedor_id,nombre,descripcion,cantidad_necesaria,unidad,prioridad,estado) VALUES (?,?,?,?,?,?,?,?)",
                    n.getProductoId(),
                    n.getComedorId(),
                    n.getNombre(),
                    n.getDescripcion(),
                    n.getCantidadNecesaria(),
                    n.getUnidad(),
                    n.getPrioridad(),
                    n.getEstado());
        } else {
            if (ejecutar(
                            "UPDATE necesidades SET producto_id=?,comedor_id=?,nombre=?,descripcion=?,cantidad_necesaria=?,unidad=?,prioridad=?,estado=? WHERE id=?",
                            n.getProductoId(),
                            n.getComedorId(),
                            n.getNombre(),
                            n.getDescripcion(),
                            n.getCantidadNecesaria(),
                            n.getUnidad(),
                            n.getPrioridad(),
                            n.getEstado(),
                            n.getId())
                    == 0) throw new IllegalArgumentException("La necesidad no existe.");
        }
    }

    public void cambiarEstado(int id, String estado) throws SQLException {
        if (ejecutar("UPDATE necesidades SET estado=? WHERE id=?", estado, id) == 0)
            throw new IllegalArgumentException("La necesidad no existe.");
    }

    private Necesidad map(ResultSet rs) throws SQLException {
        Necesidad o = new Necesidad();
        o.setId(rs.getInt("id"));
        o.setProductoId(rs.getObject("producto_id", Integer.class));
        o.setComedorId(rs.getInt("comedor_id"));
        o.setNombre(rs.getString("nombre"));
        o.setDescripcion(rs.getString("descripcion"));
        o.setCantidadNecesaria(rs.getBigDecimal("cantidad_necesaria"));
        o.setUnidad(rs.getString("unidad"));
        o.setPrioridad(rs.getString("prioridad"));
        o.setEstado(rs.getString("estado"));
        o.setComedorNombre(rs.getString("comedor_nombre"));
        return o;
    }
}
