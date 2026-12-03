package com.comedorsolidario.dao;

import com.comedorsolidario.model.Comedor;
import java.sql.*;
import java.util.*;

public class ComedorDAO extends JdbcDAO {
    /** Responsables ya registrados, incluidos los de comedores inactivos; no son roles de usuario. */
    public List<String> listarResponsables() throws SQLException {
        return consultar("SELECT DISTINCT TRIM(responsable) AS responsable FROM comedores "
                + "WHERE TRIM(responsable) <> '' ORDER BY responsable", rs -> rs.getString("responsable"));
    }

    /** Borrado físico; las claves foráneas impiden eliminar registros referenciados. */
    public void eliminar(int id) throws SQLException {
        eliminarRegistro("DELETE FROM comedores WHERE id=?", id,
                "Tiene necesidades, donaciones o campañas relacionadas. No se eliminó el comedor. Puedes desactivarlo para conservar esas relaciones.");
    }

    public List<Comedor> listar(boolean soloActivos, String zona, String distrito, String provincia)
            throws SQLException {
        String sql = "SELECT * FROM comedores WHERE 1=1";
        List<Object> parametros = new ArrayList<>();
        if (soloActivos) sql += " AND estado='ACTIVO'";
        if (zona != null && !zona.isBlank()) {
            sql += " AND LOCATE(?,zona)>0";
            parametros.add(zona);
        }
        if (distrito != null && !distrito.isBlank()) {
            // Una selección identifica un distrito completo: Lurigancho no es San Juan de Lurigancho.
            if ("Cercado de Lima".equals(distrito)) {
                sql += " AND TRIM(distrito) IN (?,?)";
                parametros.addAll(List.of(distrito, "Lima"));
            } else if ("Lurigancho".equals(distrito)) {
                sql += " AND TRIM(distrito) IN (?,?,?,?)";
                parametros.addAll(List.of(distrito, "Chosica", "Lurigancho-Chosica", "Lurigancho (Chosica)"));
            } else {
                sql += " AND TRIM(distrito)=?";
                parametros.add(distrito);
            }
        }
        if (provincia != null && !provincia.isBlank()) {
            sql += " AND TRIM(provincia)=?";
            parametros.add(provincia);
        }
        return consultar(sql + " ORDER BY nombre", this::map, parametros.toArray());
    }

    public Comedor buscar(int id) throws SQLException {
        List<Comedor> lista = consultar("SELECT * FROM comedores WHERE id=?", this::map, id);
        return lista.isEmpty() ? null : lista.get(0);
    }

    public void guardar(Comedor c) throws SQLException {
        transaccion(cn -> { guardar(cn, c); return null; });
    }

    /** Asignación explícita y atómica: nunca convierte un donador en una cuenta exclusiva. */
    public void guardarConResponsable(Comedor c, int administrador) throws SQLException {
        transaccion(cn -> {
            EntregaDAO.administrador(cn, administrador);
            Integer responsableAnterior = null;
            if (c.getId() != 0) {
                var anterior = fila(cn, "SELECT responsable,responsable_id FROM comedores WHERE id=? FOR UPDATE", c.getId());
                responsableAnterior = (Integer) anterior.get("responsable_id");
                if (c.getResponsableId() == null) c.setResponsable((String) anterior.get("responsable"));
            } else if (c.getResponsableId() == null) {
                throw new IllegalArgumentException("Selecciona una cuenta como responsable del comedor.");
            }
            if (c.getResponsableId() != null) {
                var u = fila(cn, "SELECT * FROM usuarios WHERE id=? FOR UPDATE", c.getResponsableId());
                if (!"ACTIVO".equals(u.get("estado")) && !c.getResponsableId().equals(responsableAnterior))
                    throw new IllegalArgumentException("Selecciona una cuenta activa como responsable.");
                if (!List.of("DONADOR", "COMEDOR").contains(u.get("rol")))
                    throw new IllegalArgumentException("Un administrador no puede ser responsable del comedor.");
                if ("COMEDOR".equals(u.get("rol")) && !Objects.equals(u.get("comedor_id"), c.getId()))
                    throw new IllegalArgumentException("Esta cuenta de encargado pertenece a otro comedor. Selecciona un donador o una cuenta de este comedor.");
                if (!filas(cn, "SELECT id FROM comedores WHERE responsable_id=? AND id<>? FOR UPDATE", c.getResponsableId(), c.getId()).isEmpty())
                    throw new IllegalArgumentException("La persona ya es responsable de otro comedor. Retira primero esa asignación.");
                String nombre = (u.get("nombre") + " " + u.get("apellido")).trim();
                c.setResponsable(nombre.substring(0, Math.min(nombre.length(), 120)));
            }
            guardar(cn, c);
            return null;
        });
    }

    private void guardar(Connection cn, Comedor c) throws SQLException {
        if (c.getId() == 0) {
            c.setId(alta(cn,
                    "INSERT INTO comedores(nombre,descripcion,direccion,zona,distrito,provincia,responsable,telefono,estado,responsable_id) VALUES (?,?,?,?,?,?,?,?,?,?)",
                    c.getNombre(),
                    c.getDescripcion(),
                    c.getDireccion(),
                    c.getZona(),
                    c.getDistrito(),
                    c.getProvincia(),
                    c.getResponsable(),
                    c.getTelefono(),
                    c.getEstado(), c.getResponsableId()));
        } else {
            if (cambio(cn,
                            "UPDATE comedores SET nombre=?,descripcion=?,direccion=?,zona=?,distrito=?,provincia=?,responsable=?,telefono=?,estado=?,responsable_id=? WHERE id=?",
                            c.getNombre(),
                            c.getDescripcion(),
                            c.getDireccion(),
                            c.getZona(),
                            c.getDistrito(),
                            c.getProvincia(),
                            c.getResponsable(),
                            c.getTelefono(),
                            c.getEstado(),
                            c.getResponsableId(),
                            c.getId())
                    == 0) throw new IllegalArgumentException("El comedor ya no existe.");
        }
    }

    public void cambiarEstado(int id, String estado) throws SQLException {
        if (ejecutar("UPDATE comedores SET estado=? WHERE id=?", estado, id) == 0)
            throw new IllegalArgumentException("El comedor no existe.");
    }

    public long total(boolean activos) throws SQLException {
        return contar("SELECT COUNT(*) FROM comedores" + (activos ? " WHERE estado='ACTIVO'" : ""));
    }

    private Comedor map(ResultSet rs) throws SQLException {
        Comedor o = new Comedor();
        o.setId(rs.getInt("id"));
        o.setNombre(rs.getString("nombre"));
        o.setDescripcion(rs.getString("descripcion"));
        o.setDireccion(rs.getString("direccion"));
        o.setZona(rs.getString("zona"));
        o.setDistrito(rs.getString("distrito"));
        o.setProvincia(rs.getString("provincia"));
        o.setResponsable(rs.getString("responsable"));
        o.setResponsableId(rs.getObject("responsable_id", Integer.class));
        o.setTelefono(rs.getString("telefono"));
        o.setEstado(rs.getString("estado"));
        o.setFechaRegistro(
                rs.getTimestamp("fecha_registro") == null
                        ? null
                        : rs.getTimestamp("fecha_registro").toLocalDateTime());
        return o;
    }
}
