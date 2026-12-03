import com.comedorsolidario.util.ConexionBD;
import java.sql.*;
import java.nio.file.*;
import java.nio.charset.StandardCharsets;
import java.util.*;

/** Solo lectura: exporta metadatos de estructura. Nunca lee filas de negocio ni ejecuta DDL. */
class ExportarModeloDatos {
 static List<Map<String,Object>> consulta(Connection c,String sql,Object... args)throws SQLException {
  try(PreparedStatement p=c.prepareStatement(sql)){for(int i=0;i<args.length;i++)p.setObject(i+1,args[i]);
   try(ResultSet r=p.executeQuery()){var rows=new ArrayList<Map<String,Object>>();while(r.next()){var row=new LinkedHashMap<String,Object>();for(int j=1;j<=r.getMetaData().getColumnCount();j++)row.put(r.getMetaData().getColumnLabel(j),r.getObject(j));rows.add(row);}return rows;}}
 }
 static String json(Object v){
  if(v==null)return "null";
  if(v instanceof Number || v instanceof Boolean)return v.toString();
  if(v instanceof Map<?,?> m){var j=new StringJoiner(",","{","}");m.forEach((k,x)->j.add(json(k.toString())+":"+json(x)));return j.toString();}
  if(v instanceof Iterable<?> l){var j=new StringJoiner(",","[","]");for(Object x:l)j.add(json(x));return j.toString();}
  return "\""+v.toString().replace("\\","\\\\").replace("\"","\\\"").replace("\r","\\r").replace("\n","\\n").replace("\t","\\t")+"\"";
 }
 public static void main(String[] args)throws Exception {
  if(args.length!=2 || !Set.of("habitual","pruebas").contains(args[0]))throw new IllegalArgumentException("Uso: habitual|pruebas archivo.json");
  try(Connection c=ConexionBD.getConnection()){
   c.setReadOnly(true);String schema=c.getCatalog();
   if(!"comedor_solidario".equals(schema))throw new IllegalStateException("Esquema inesperado; no se exporta.");
   var meta=new LinkedHashMap<String,Object>();meta.put("origen",args[0]);meta.put("esquema",schema);meta.put("mysql",c.getMetaData().getDatabaseProductVersion());
   var tablas=consulta(c,"SELECT TABLE_NAME nombre, ENGINE motor, TABLE_COLLATION collation FROM information_schema.TABLES WHERE TABLE_SCHEMA=? AND TABLE_TYPE='BASE TABLE' ORDER BY TABLE_NAME",schema);
   for(var t:tablas){String nombre=t.get("nombre").toString();
    if(!nombre.matches("[a-z_]+"))throw new IllegalStateException("Nombre no admitido.");
    t.put("columnas",consulta(c,"SELECT COLUMN_NAME nombre,COLUMN_TYPE tipo,IS_NULLABLE nullable,COLUMN_DEFAULT defecto,COLUMN_KEY clave,EXTRA extra,GENERATION_EXPRESSION generada FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=? AND TABLE_NAME=? ORDER BY ORDINAL_POSITION",schema,nombre));
    t.put("indices",consulta(c,"SELECT INDEX_NAME nombre,NON_UNIQUE no_unico,SEQ_IN_INDEX posicion,COLUMN_NAME columna FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=? AND TABLE_NAME=? ORDER BY INDEX_NAME,SEQ_IN_INDEX",schema,nombre));
    t.put("relaciones",consulta(c,"SELECT k.CONSTRAINT_NAME nombre,k.COLUMN_NAME columna,k.REFERENCED_TABLE_NAME tabla_destino,k.REFERENCED_COLUMN_NAME columna_destino,r.UPDATE_RULE al_actualizar,r.DELETE_RULE al_eliminar FROM information_schema.KEY_COLUMN_USAGE k JOIN information_schema.REFERENTIAL_CONSTRAINTS r ON r.CONSTRAINT_SCHEMA=k.CONSTRAINT_SCHEMA AND r.CONSTRAINT_NAME=k.CONSTRAINT_NAME AND r.TABLE_NAME=k.TABLE_NAME WHERE k.TABLE_SCHEMA=? AND k.TABLE_NAME=? AND k.REFERENCED_TABLE_NAME IS NOT NULL ORDER BY k.CONSTRAINT_NAME,k.ORDINAL_POSITION",schema,nombre));
    t.put("checks",consulta(c,"SELECT tc.CONSTRAINT_NAME nombre,cc.CHECK_CLAUSE expresion FROM information_schema.TABLE_CONSTRAINTS tc JOIN information_schema.CHECK_CONSTRAINTS cc ON cc.CONSTRAINT_SCHEMA=tc.CONSTRAINT_SCHEMA AND cc.CONSTRAINT_NAME=tc.CONSTRAINT_NAME WHERE tc.TABLE_SCHEMA=? AND tc.TABLE_NAME=? AND tc.CONSTRAINT_TYPE='CHECK' ORDER BY tc.CONSTRAINT_NAME",schema,nombre));
    try(Statement p=c.createStatement();ResultSet r=p.executeQuery("SHOW CREATE TABLE `"+nombre+"`")){r.next();t.put("ddl",r.getString(2).replaceAll(" AUTO_INCREMENT=\\d+", ""));}
   }
   meta.put("tablas",tablas);Path salida=Path.of(args[1]);Files.createDirectories(salida.toAbsolutePath().getParent());Files.writeString(salida,json(meta),StandardCharsets.UTF_8);
   System.out.println("Exportadas "+tablas.size()+" tablas (solo estructura) desde "+args[0]+" a "+salida);
  }
 }
}
