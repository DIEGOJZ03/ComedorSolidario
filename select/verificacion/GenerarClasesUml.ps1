param([string]$Carpeta=(Join-Path $PSScriptRoot '../docs/diagrama-clases-actualizado'))
$ErrorActionPreference='Stop'
$clases=@(Get-Content (Join-Path $Carpeta 'clases-reales.json') -Raw -Encoding utf8 | ConvertFrom-Json)
$porNombre=@{};foreach($c in $clases){$porNombre[$c.nombre]=$c}
function Alias($nombre){return ($nombre -replace '^com\.comedorsolidario\.','' -replace '\.','_')}
function Escribir($archivo,$contenido){[IO.File]::WriteAllText((Join-Path $Carpeta $archivo),$contenido,[Text.UTF8Encoding]::new($false))}
function Visibilidad($mod){if($mod -match 'public'){return '+'};if($mod -match 'protected'){return '#'};if($mod -match 'private'){return '-'};return '~'}
function Accesor($clase,$metodo){
 if($metodo.constructor){return $false}
 if($metodo.nombre -match '^(get|set|is)(.+)$'){
  $prop=$Matches[2];$prop=$prop.Substring(0,1).ToLowerInvariant()+$prop.Substring(1)
  return $prop -in @($clase.campos | ForEach-Object {$_.nombre})
 };return $false
}
$asociaciones=@(
 @('Usuario','Comedor','0..*','0..1','comedorId (asignación por ID)'),
 @('Donacion','Usuario','0..*','1','donanteId (ID)'),
 @('Donacion','Comedor','0..*','1','comedorId (ID)'),
 @('Necesidad','Comedor','0..*','1','comedorId (ID)'),
 @('Necesidad','Producto','0..*','0..1','productoId (ID)'),
 @('Campania','Comedor','0..*','1','comedorId (ID)'),
 @('Donacion','PuntoAcopio','0..*','0..1','puntoAcopioId (ID)'),
 @('SolicitudRecojo','Donacion','0..1','1','donacionId (ID)'),
 @('DetalleRutaRecojo','RutaRecojo','0..*','1','rutaId (ID)'),
 @('DetalleRutaRecojo','SolicitudRecojo','0..*','1','solicitudId (ID)')
)
function Generar($archivo,$seleccion,$completo,$titulo,$dependencias){
 $seleccion=@($seleccion)
 $soloModelo=@($seleccion | Where-Object paquete -ne 'com.comedorsolidario.model').Count -eq 0
 $lineas=[Collections.Generic.List[string]]::new()
 @('@startuml','!pragma layout smetana','skinparam dpi 150','skinparam shadowing false','skinparam backgroundColor white','skinparam defaultFontName SansSerif','skinparam defaultFontSize 12','skinparam classAttributeIconSize 0','skinparam classBackgroundColor #F1F8F4','skinparam classBorderColor #24634D','skinparam ArrowColor #6B7881','skinparam ArrowFontSize 9','skinparam nodesep 35','skinparam ranksep 55','hide empty members',('title '+$titulo)) | ForEach-Object {$lineas.Add($_)}
 if($soloModelo){$lineas.Add('left to right direction')}
 foreach($grupo in @($seleccion | Group-Object paquete)){
  $color=if($grupo.Name -like '*.controller*'){'#EAF2FD'}elseif($grupo.Name -like '*.dao'){'#FFF3DE'}elseif($grupo.Name -like '*.service*'){'#F3EBFA'}else{'#F1F8F4'}
  if(-not $soloModelo){$lineas.Add('package "'+$grupo.Name+'" as '+(Alias $grupo.Name)+' '+$color+' {')}
  foreach($c in $grupo.Group){
   $tipo=if($c.tipo -eq 'INTERFACE'){'interface'}elseif($c.modificadores -match 'abstract'){'abstract class'}else{'class'}
   $etiqueta=if($c.nombre -like '*JdbcDAO.*'){'JdbcDAO.'+$c.simple}else{$c.simple}
   if($c.genericos.Count){$etiqueta+='<'+($c.genericos -join ', ')+ '>'}
   $st=if($c.anotaciones -match '^@Controller'){' <<Spring MVC>>'}elseif($c.anotaciones -match '^@Service'){' <<Spring Service>>'}elseif($c.anotaciones -match '^@Configuration'){' <<Spring Configuration>>'}elseif($c.nombre -like '*.controller.*'){' <<Servlet>>'}elseif($c.nombre -like '*.dao.*'){' <<DAO>>'}else{''}
   if($c.tipo -eq 'INTERFACE'){$st=' <<interfaz interna>>'}
   $lineas.Add($tipo+' "'+$etiqueta+'" as '+(Alias $c.nombre)+$st+' {')
   foreach($f in $c.campos){
    $static=if($f.modificadores -match 'static'){'{static} '}else{''}
    $lineas.Add('  {field} '+$static+(Visibilidad $f.modificadores)+' '+$f.nombre+' : '+$f.tipo)
   }
   foreach($m in $c.metodos){
    if(-not $completo -and (Accesor $c $m)){continue}
    $static=if($m.modificadores -match 'static'){'{static} '}else{''}
    $vis=if($c.tipo -eq 'INTERFACE' -and $m.modificadores -eq '[]'){'+'}else{Visibilidad $m.modificadores}
    $genericos=if($m.genericos.Count){'<'+($m.genericos -join ', ')+'> '}else{''}
    $ret=if($m.constructor){''}else{' : '+$m.retorno}
    $lineas.Add('  {method} '+$static+$vis+' '+$genericos+$m.nombre+'('+($m.parametros -join ', ')+')'+$ret)
   }
   $lineas.Add('}')
  };if(-not $soloModelo){$lineas.Add('}')}
 }
 $nombres=@($seleccion | ForEach-Object {$_.nombre})
 if('com.comedorsolidario.controller.BaseServlet' -in $nombres){$lineas.Add('class "jakarta.servlet.http.HttpServlet" as HttpServlet <<externa Jakarta>>');$lineas.Add('HttpServlet <|-- controller_BaseServlet')}
 if('com.comedorsolidario.filter.SeguridadFilter' -in $nombres){$lineas.Add('interface "jakarta.servlet.Filter" as Filter <<externa Jakarta>>');$lineas.Add('Filter <|.. filter_SeguridadFilter')}
 foreach($c in $seleccion){
  if($c.padre -in $nombres){$lineas.Add((Alias $c.padre)+' <|-- '+(Alias $c.nombre))}
  if($dependencias){foreach($dep in $c.dependencias){if($dep -in $nombres -and $dep -ne $c.padre){$lineas.Add((Alias $c.nombre)+' ..> '+(Alias $dep))}}}
 }
 $modelos=@($seleccion | Where-Object paquete -eq 'com.comedorsolidario.model' | ForEach-Object {$_.simple})
 foreach($a in $asociaciones){if($a[0] -in $modelos -and $a[1] -in $modelos){$lineas.Add('model_'+$a[1]+' "'+$a[3]+'" -- "'+$a[2]+'" model_'+$a[0]+' : '+$a[4])}}
 if('ResumenProducto' -in $modelos -and 'Necesidad' -in $modelos){$lineas.Add('model_ResumenProducto "0..*" o-- "0..*" model_Necesidad : necesidades (List compartida)')}
 if('com.comedorsolidario.dao.EntregaDAO' -in $nombres){$lineas.Add('note bottom of dao_EntregaDAO');$lineas.Add('  Recepciones, incidencias y eventos se consultan');$lineas.Add('  mediante List<Map<String,Object>>.');$lineas.Add('  No hay clases Recepcion o Incidencia en el código.');$lineas.Add('  Solo el COMEDOR destinatario confirma la recepción.');$lineas.Add('end note')}
 $lineas.Add('legend bottom')
 $lineas.Add('  Código real del 1 de diciembre de 2026. + público · - privado · # protegido · ~ paquete.')
 $lineas.Add('  Líneas continuas con cardinalidad: relaciones del dominio implementadas por campos ID.')
 $lineas.Add('  Triángulo: herencia/implementación. Línea punteada: dependencia Java observada en el fuente.')
 if(-not $completo){$lineas.Add('  Se omiten accesores triviales get/set/is; se conservan atributos, constructores y operaciones calculadas.')}
 $lineas.Add('  Relaciones por ID no equivalen a atributos de tipo objeto. Sin clases ni servicios inventados.')
 if('Usuario' -in $modelos){$lineas.Add('  Usuario.rol es String: ADMIN / DONADOR / COMEDOR. No hay subclases por rol; COMEDOR usa comedorId.')}
 $lineas.Add('endlegend');$lineas.Add('@enduml')
 Escribir $archivo ($lineas -join "`n")
}
Generar 'clases-modelo-informe.puml' @($clases | Where-Object paquete -eq 'com.comedorsolidario.model') $false 'Comedor Solidario — Diagrama de clases del modelo de negocio' $false
Generar 'clases-proyecto-completo.puml' $clases $true 'Comedor Solidario — Clases completas de la implementación actual' $true
foreach($grupo in @(
 @('clases-controladores.puml','Controladores y seguridad',@('com.comedorsolidario.controller','com.comedorsolidario.controller.logistica','com.comedorsolidario.filter','com.comedorsolidario.config')),
 @('clases-persistencia.puml','Persistencia, servicios y utilidades',@('com.comedorsolidario.dao','com.comedorsolidario.service','com.comedorsolidario.service.logistica','com.comedorsolidario.util'))
)){
 Generar $grupo[0] @($clases | Where-Object {$_.paquete -in $grupo[2]}) $true ('Comedor Solidario — '+$grupo[1]) $true
}
$md=[Collections.Generic.List[string]]::new();$md.Add('# Inventario de clases y operaciones reales');$md.Add('');$md.Add('55 clases principales y 2 interfaces internas: 57 tipos del proyecto. Análisis sintáctico y semántico con javac --release 21; no se ejecutaron clases ni se accedió a MySQL.');$md.Add('')
foreach($c in $clases){
 $md.Add('## '+$c.nombre);$md.Add('');$md.Add('Fuente: `'+($c.archivo -replace '\\','/')+'`.');$md.Add('')
 $md.Add('Modificadores: `'+$c.modificadores+'`. Padre: `'+$c.padre+'`.');$md.Add('')
 if($c.anotaciones.Count){$md.Add('Anotaciones: `'+($c.anotaciones -join '`, `')+'`.');$md.Add('')}
 $md.Add('### Atributos declarados');$md.Add('');foreach($f in $c.campos){$md.Add('- `'+$f.modificadores+' '+$f.tipo+' '+$f.nombre+'`.')}
 $md.Add('');$md.Add('### Constructores y métodos declarados');$md.Add('');foreach($m in $c.metodos){$md.Add('- `'+$m.modificadores+' '+$m.nombre+'('+($m.parametros -join ', ')+')'+$(if(-not $m.constructor){' : '+$m.retorno}else{''})+'`.')}
 $md.Add('');$md.Add('Dependencias Java: '+(($c.dependencias | ForEach-Object {'`'+$_+'`'}) -join ', ')+'.');$md.Add('')
}
Escribir 'inventario-clases.md' ($md -join "`n")
Write-Output "Diagramas generados desde $($clases.Count) tipos reales; vista del modelo: 11 clases."
