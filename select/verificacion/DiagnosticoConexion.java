import com.comedorsolidario.util.ConexionBD;
import java.sql.*;

/** Diagnóstico de solo lectura. No muestra contraseñas ni datos personales. */
class DiagnosticoConexion {
    public static void main(String[] args) {
        try (Connection cn = ConexionBD.getConnection()) {
            System.out.println("CONEXION OK: " + cn.getCatalog());
            System.out.println("Java: " + Runtime.version() + "; MySQL: " + cn.getMetaData().getDatabaseProductVersion());
            boolean completo = true;
            for (String table : new String[] {"usuarios", "comedores", "necesidades", "donaciones", "productos", "campanias",
                    "puntos_acopio", "solicitudes_recojo", "rutas_recojo", "detalle_ruta_recojo", "historial_donacion", "historial_usuario",
                    "configuracion", "recepciones_donacion", "incidencias_entrega"}) {
                try (ResultSet rs = cn.getMetaData().getTables(cn.getCatalog(), null, table, new String[] {"TABLE"})) {
                    boolean existe=rs.next();completo &= existe;
                    System.out.println(table + ": " + (existe ? "OK" : "FALTA"));
                }
            }
            for (String[] col : new String[][] {{"necesidades", "producto_id"}, {"donaciones", "activo"},
                    {"usuarios", "comedor_id"}, {"comedores", "responsable_id"}, {"donaciones", "modalidad"}, {"donaciones", "punto_acopio_id"}, {"donaciones", "motivo"}}) {
                try (ResultSet rs = cn.getMetaData().getColumns(cn.getCatalog(), null, col[0], col[1])) {
                    boolean existe=rs.next();completo &= existe;
                    System.out.println(col[0] + "." + col[1] + ": " + (existe ? "OK" : "FALTA"));
                }
            }
            try (PreparedStatement ps=cn.prepareStatement("SELECT COLUMN_TYPE FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=? AND TABLE_NAME='usuarios' AND COLUMN_NAME='rol'")) {
                ps.setString(1,cn.getCatalog());
                try(ResultSet rs=ps.executeQuery()) {
                    boolean rolComedor=rs.next() && rs.getString(1).contains("'COMEDOR'");completo &= rolComedor;
                    System.out.println("Rol COMEDOR: "+(rolComedor?"OK":"FALTA"));
                }
            }
            if(!completo) {
                System.out.println("ESQUEMA INCOMPLETO: revisar y aplicar manualmente los SQL segun docs/EJECUTAR_EN_OTRO_EQUIPO.md. No se modifico la base.");
                System.exit(2);
            }
            System.out.println("ESQUEMA COMPLETO: 15 tablas y ampliaciones T3 disponibles. Diagnostico de solo lectura.");
        } catch (SQLException e) {
            System.out.println("CONEXION FALLIDA: SQLState=" + e.getSQLState() + "; codigo=" + e.getErrorCode());
            System.out.println(e.getMessage());
            Throwable causa = e.getCause();
            while (causa != null) {
                System.out.println("Causa: " + causa.getClass().getSimpleName() + ": " + causa.getMessage());
                causa = causa.getCause();
            }
            System.exit(1);
        }
    }
}
