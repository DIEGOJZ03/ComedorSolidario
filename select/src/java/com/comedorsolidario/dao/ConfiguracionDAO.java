package com.comedorsolidario.dao;

import java.sql.*;
import java.util.*;

public class ConfiguracionDAO extends JdbcDAO {
    public static int limite(Connection c, String clave) throws SQLException {
        return ((Number) fila(c,"SELECT valor FROM configuracion WHERE clave=?",clave).get("valor")).intValue();
    }
    public List<Map<String,Object>> listar() throws SQLException {
        return transaccion(c -> filas(c,"SELECT * FROM configuracion ORDER BY clave"));
    }
    public void guardar(int activas,int lote,int actor) throws SQLException {
        if(activas<1 || activas>100 || lote<1 || lote>5 || lote>activas)
            throw new IllegalArgumentException("Usa entre 1 y 100 donaciones activas y entre 1 y 5 por lote, sin superar el límite activo.");
        transaccion(c->{
            if(!"ADMIN".equals(fila(c,"SELECT rol FROM usuarios WHERE id=? AND estado='ACTIVO' FOR UPDATE",actor).get("rol")))
                throw new IllegalArgumentException("Solo ADMIN configura el sistema.");
            cambio(c,"UPDATE configuracion SET valor=?,actualizado_por=? WHERE clave='MAX_DONACIONES_ACTIVAS'",activas,actor);
            cambio(c,"UPDATE configuracion SET valor=?,actualizado_por=? WHERE clave='MAX_DONACIONES_LOTE'",lote,actor);
            return null;
        });
    }
}
