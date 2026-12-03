import com.sun.source.tree.*;
import com.sun.source.util.*;
import javax.tools.*;
import javax.lang.model.element.*;
import java.nio.file.*;
import java.nio.charset.StandardCharsets;
import java.util.*;

/** Analiza los fuentes Java con javac. No ejecuta clases ni modifica el código de la aplicación. */
class ExportarClasesUml {
 static String json(Object v){
  if(v==null)return "null";if(v instanceof Boolean || v instanceof Number)return v.toString();
  if(v instanceof Map<?,?> m){var j=new StringJoiner(",","{","}");m.forEach((k,x)->j.add(json(k.toString())+":"+json(x)));return j.toString();}
  if(v instanceof Iterable<?> l){var j=new StringJoiner(",","[","]");for(Object x:l)j.add(json(x));return j.toString();}
  return "\""+v.toString().replace("\\","\\\\").replace("\"","\\\"").replace("\n","\\n").replace("\r","\\r").replace("\t","\\t")+"\"";
 }
 public static void main(String[] args)throws Exception {
  Path root=Path.of("src/java");List<Path> paths;
  try(var s=Files.walk(root)){paths=s.filter(p->p.toString().endsWith(".java")).sorted().toList();}
  JavaCompiler compiler=ToolProvider.getSystemJavaCompiler();var diagnostics=new DiagnosticCollector<JavaFileObject>();
  try(var manager=compiler.getStandardFileManager(diagnostics,null,StandardCharsets.UTF_8)){
   var task=(JavacTask)compiler.getTask(null,manager,diagnostics,List.of("-proc:none","--release","21","-classpath",System.getProperty("java.class.path")),null,manager.getJavaFileObjectsFromPaths(paths));
   List<CompilationUnitTree> units=new ArrayList<>();task.parse().forEach(units::add);task.analyze();
   var errors=diagnostics.getDiagnostics().stream().filter(d->d.getKind()==Diagnostic.Kind.ERROR).toList();
   if(!errors.isEmpty())throw new IllegalStateException(errors.toString());
   var trees=Trees.instance(task);List<Map<String,Object>> clases=new ArrayList<>();
   for(var unit:units){new TreePathScanner<Void,Void>(){
    public Void visitClass(ClassTree cls,Void ignored){
     Element element=trees.getElement(getCurrentPath());
     if(!(element instanceof TypeElement type) || cls.getSimpleName().isEmpty())return super.visitClass(cls,ignored);
     String qualified=type.getQualifiedName().toString();if(!qualified.startsWith("com.comedorsolidario."))return null;
     var row=new LinkedHashMap<String,Object>();row.put("nombre",qualified);row.put("simple",type.getSimpleName().toString());row.put("paquete",task.getElements().getPackageOf(type).toString());
     row.put("archivo",Path.of(unit.getSourceFile().toUri()).toAbsolutePath().normalize().toString());
     row.put("tipo",cls.getKind().toString());row.put("modificadores",cls.getModifiers().getFlags().toString());row.put("anotaciones",cls.getModifiers().getAnnotations().stream().map(Object::toString).toList());
     row.put("genericos",type.getTypeParameters().stream().map(Object::toString).toList());
     row.put("padre",type.getSuperclass().toString());row.put("interfaces",type.getInterfaces().stream().map(Object::toString).toList());
     List<Map<String,Object>> campos=new ArrayList<>(),metodos=new ArrayList<>();
     for(Tree member:cls.getMembers()){
      if(member instanceof VariableTree v){var f=new LinkedHashMap<String,Object>();f.put("nombre",v.getName().toString());f.put("tipo",v.getType().toString());f.put("modificadores",v.getModifiers().getFlags().toString());campos.add(f);}
      else if(member instanceof MethodTree m){var f=new LinkedHashMap<String,Object>();f.put("nombre",m.getReturnType()==null?type.getSimpleName().toString():m.getName().toString());f.put("constructor",m.getReturnType()==null);f.put("retorno",m.getReturnType()==null?"":m.getReturnType().toString());f.put("parametros",m.getParameters().stream().map(p->p.getName()+" : "+p.getType()).toList());f.put("modificadores",m.getModifiers().getFlags().toString());f.put("genericos",m.getTypeParameters().stream().map(Object::toString).toList());metodos.add(f);}
     }
     var deps=new TreeSet<String>();
     new TreePathScanner<Void,Void>(){
      void add(){Element e=trees.getElement(getCurrentPath());
       if(e instanceof TypeElement t){String q=t.getQualifiedName().toString();if(q.startsWith("com.comedorsolidario.")&&!q.equals(qualified))deps.add(q);}}
      public Void visitIdentifier(IdentifierTree n,Void p){add();return super.visitIdentifier(n,p);}
      public Void visitMemberSelect(MemberSelectTree n,Void p){add();return super.visitMemberSelect(n,p);}
     }.scan(getCurrentPath(),null);
     row.put("campos",campos);row.put("metodos",metodos);row.put("dependencias",deps);clases.add(row);
     return super.visitClass(cls,ignored);
    }
   }.scan(unit,null);}
   Path out=Path.of("docs/diagrama-clases-actualizado/clases-reales.json");Files.createDirectories(out.getParent());Files.writeString(out,json(clases),StandardCharsets.UTF_8);
   System.out.println("Analizados "+paths.size()+" archivos Java; "+clases.size()+" tipos incluyendo interfaces internas. Sin errores de análisis.");
  }
 }
}
