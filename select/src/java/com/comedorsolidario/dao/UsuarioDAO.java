package com.comedorsolidario.dao;

import com.comedorsolidario.model.Usuario;
import java.sql.*;
import java.util.*;

public class UsuarioDAO extends JdbcDAO {
    private static final String CONSULTA = "SELECT u.*, (SELECT c.id FROM comedores c WHERE c.responsable_id=u.id AND c.estado='ACTIVO') comedor_responsable_id FROM usuarios u";
    /** Borrado físico; las claves foráneas impiden eliminar registros referenciados. */
    public void eliminar(int id) throws SQLException {
        eliminarRegistro("DELETE FROM usuarios WHERE id=? AND rol IN ('DONADOR','COMEDOR')", id,
                "La cuenta tiene donaciones, recepciones o un comedor relacionado. No se eliminó. Puedes desactivarla para conservar su historial.");
    }

    public Usuario buscarEmail(String email) throws SQLException {
        List<Usuario> lista = consultar(CONSULTA + " WHERE u.email=?", this::map, email);
        return lista.isEmpty() ? null : lista.get(0);
    }

    public Usuario buscar(int id) throws SQLException {
        List<Usuario> lista = consultar(CONSULTA + " WHERE u.id=?", this::map, id);
        return lista.isEmpty() ? null : lista.get(0);
    }

    public List<Usuario> listar() throws SQLException {
        return consultar(CONSULTA + " ORDER BY u.id DESC", this::map);
    }

    /** Cuentas activas; nunca se muestran administradores como posibles responsables. */
    public List<Usuario> listarCandidatosResponsables(Integer actual) throws SQLException {
        return consultar(CONSULTA + " WHERE (u.estado='ACTIVO' OR u.id=?) AND u.rol IN ('DONADOR','COMEDOR') ORDER BY u.nombre,u.apellido,u.id", this::map, actual);
    }

    public void registrar(Usuario u) throws SQLException {
        ejecutar(
                "INSERT INTO usuarios(nombre,apellido,email,password_hash,telefono,rol) VALUES (?,?,?,?,?,'DONADOR')",
                u.getNombre(),
                u.getApellido(),
                u.getEmail(),
                u.getPasswordHash(),
                u.getTelefono());
    }

    public void actualizarPerfil(Usuario u) throws SQLException {
        ejecutar(
                "UPDATE usuarios SET nombre=?,apellido=?,telefono=? WHERE id=? AND rol='DONADOR'",
                u.getNombre(),
                u.getApellido(),
                u.getTelefono(),
                u.getId());
    }

    public void guardarAdministrado(Usuario u) throws SQLException {
        if(u.getId()==0) ejecutar("INSERT INTO usuarios(nombre,apellido,email,password_hash,telefono,rol,estado) VALUES(?,?,?,?,?,'DONADOR',?)",u.getNombre(),u.getApellido(),u.getEmail(),u.getPasswordHash(),u.getTelefono(),u.getEstado());
        else if(ejecutar("UPDATE usuarios SET nombre=?,apellido=?,email=?,telefono=? WHERE id=? AND rol='DONADOR'",u.getNombre(),u.getApellido(),u.getEmail(),u.getTelefono(),u.getId())!=1)
            throw new IllegalArgumentException("El donador no existe. Las cuentas ADMIN están protegidas.");
    }
    public void cambiarEstado(int id,String estado) throws SQLException {
        if(ejecutar("UPDATE usuarios SET estado=? WHERE id=? AND rol='DONADOR'",estado,id)!=1)
            throw new IllegalArgumentException("El donador no existe. Las cuentas ADMIN están protegidas.");
    }
    public long totalDonadores() throws SQLException {
        return contar("SELECT COUNT(*) FROM usuarios WHERE rol='DONADOR'");
    }

    private Usuario map(ResultSet rs) throws SQLException {
        Usuario o = new Usuario();
        o.setId(rs.getInt("id"));
        o.setNombre(rs.getString("nombre"));
        o.setApellido(rs.getString("apellido"));
        o.setEmail(rs.getString("email"));
        o.setPasswordHash(rs.getString("password_hash"));
        o.setTelefono(rs.getString("telefono"));
        o.setRol(rs.getString("rol"));
        o.setComedorId(rs.getObject("comedor_id", Integer.class));
        o.setComedorResponsableId(rs.getObject("comedor_responsable_id", Integer.class));
        o.setEstado(rs.getString("estado"));
        o.setFechaRegistro(
                rs.getTimestamp("fecha_registro") == null
                        ? null
                        : rs.getTimestamp("fecha_registro").toLocalDateTime());
        return o;
    }
}
