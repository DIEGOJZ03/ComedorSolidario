import java.nio.file.*;
import java.sql.*;

/** Instalacion de prueba exclusivamente en MySQL desechable 127.0.0.1:3308 y sin esquema previo. */
class VerificarInstalacionLimpia {
    public static void main(String[] args) throws Exception {
        if(args.length!=1 || !"instalar-solo-pruebas".equals(args[0])
                || !String.valueOf(System.getenv("CS_DB_URL")).startsWith("jdbc:mysql://127.0.0.1:3308/"))
            throw new IllegalStateException("Solo se permite MySQL desechable en 127.0.0.1:3308 con confirmacion instalar-solo-pruebas.");
        Class.forName("com.mysql.cj.jdbc.Driver");
        try(Connection c=DriverManager.getConnection("jdbc:mysql://127.0.0.1:3308/?sslMode=DISABLED&allowPublicKeyRetrieval=true","root","")) {
            try(PreparedStatement ps=c.prepareStatement("SELECT COUNT(*) FROM information_schema.SCHEMATA WHERE SCHEMA_NAME=?")) {
                ps.setString(1,"comedor_solidario");
                try(ResultSet rs=ps.executeQuery()) {rs.next();if(rs.getInt(1)!=0)throw new IllegalStateException("La instancia ya contiene comedor_solidario; no se reinstala ni se borra.");}
            }
            for(String archivo:new String[]{"comedor_solidario.sql","migracion_t3_logistica.sql","migracion_t3_comedor_entregas.sql","migracion_t3_responsables.sql"}) {
                String sql=Files.readString(Path.of("database",archivo)).replaceAll("(?m)^\\s*--.*$","");
                try(Statement s=c.createStatement()) {for(String sentencia:sql.split(";"))if(!sentencia.isBlank())s.execute(sentencia);}
                System.out.println("SQL DE PRUEBA OK: "+archivo);
            }
            c.setCatalog("comedor_solidario");
            try(PreparedStatement ps=c.prepareStatement("SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA=? AND TABLE_TYPE='BASE TABLE'")) {
                ps.setString(1,"comedor_solidario");
                try(ResultSet rs=ps.executeQuery()) {rs.next();if(rs.getInt(1)!=15)throw new AssertionError("Se esperaban 15 tablas.");}
            }
            System.out.println("INSTALACION LIMPIA OK: 15 tablas. Solo instancia desechable 3308.");
        }
    }
}
