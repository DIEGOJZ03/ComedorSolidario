param([string]$Carpeta = (Join-Path $PSScriptRoot '../docs/modelo-datos-actualizado'))
$ErrorActionPreference='Stop'
$meta=Get-Content (Join-Path $Carpeta 'esquema-completo.json') -Raw -Encoding utf8 | ConvertFrom-Json
$habitual=Get-Content (Join-Path $Carpeta 'esquema-habitual.json') -Raw -Encoding utf8 | ConvertFrom-Json
$tablas=@($meta.tablas)
$columnas=($tablas | ForEach-Object {$_.columnas.Count} | Measure-Object -Sum).Sum
$relaciones=($tablas | ForEach-Object {$_.relaciones.Count} | Measure-Object -Sum).Sum
$nuevas=@($tablas | Where-Object {$_.nombre -notin $habitual.tablas.nombre} | ForEach-Object {$_.nombre})
function Escribir($archivo,$texto){[IO.File]::WriteAllText((Join-Path $Carpeta $archivo),$texto,[Text.UTF8Encoding]::new($false))}
function Unica($tabla,$campo){return @($tabla.indices | Group-Object nombre | Where-Object {$_.Count -eq 1 -and [int]$_.Group[0].no_unico -eq 0 -and $_.Group[0].columna -eq $campo}).Count -gt 0}
function Modelo($resumen){
 $lineas=[Collections.Generic.List[string]]::new()
 @('@startuml','!pragma layout smetana','hide circle','skinparam dpi 160','skinparam shadowing false','skinparam backgroundColor white','skinparam linetype ortho','skinparam defaultFontName SansSerif','skinparam defaultFontSize 13','skinparam nodesep 42','skinparam ranksep 58','skinparam entityBackgroundColor #F1F8F4','skinparam entityBorderColor #24634D','skinparam ArrowColor #536575','skinparam ArrowFontSize 10','skinparam titleFontSize 22',
 'skinparam classBackgroundColor #F1F8F4','skinparam classBorderColor #24634D',
 'title Comedor Solidario — Modelo de datos T3 actualizado',
 "caption $($tablas.Count) tablas · $columnas columnas · $relaciones claves foráneas · ADMIN / DONADOR / COMEDOR") | ForEach-Object {$lineas.Add($_)}
 foreach($t in $tablas){
  $color=if($t.nombre -in $nuevas){' #EAF2FD'}else{''}
  $lineas.Add('entity "'+$t.nombre+'" as '+$t.nombre+$color+' {')
  foreach($c in $t.columnas){
   $pk=$c.clave -eq 'PRI';$fk=$c.nombre -in @($t.relaciones | ForEach-Object {$_.columna})
   if($resumen -and -not ($pk -or $fk)){continue}
   $marcas=[Collections.Generic.List[string]]::new()
   if($pk){$marcas.Add('PK')};if($fk){$marcas.Add('FK')};if((Unica $t $c.nombre) -and -not $pk){$marcas.Add('UQ')}
   if($c.extra -match 'GENERATED' -and $c.generada){$marcas.Add('GENERADA')}
   $prefijo=if($c.nullable -eq 'NO'){'* '}else{'  '}
   $tipo=if($c.tipo -like 'enum*'){'ENUM'}else{$c.tipo.ToUpperInvariant()}
   $sufijo=if($marcas.Count){' <<'+($marcas -join ', ')+'>>'}else{''}
   $lineas.Add('  {field} '+$prefijo+$c.nombre+' : '+$tipo+$sufijo)
  }
  $lineas.Add('}')
 }
 foreach($t in $tablas){foreach($f in $t.relaciones){
  $c=$t.columnas | Where-Object nombre -eq $f.columna
  $padre=if($c.nullable -eq 'YES'){'|o'}else{'||'}
  $hijo=if(Unica $t $f.columna){'o|'}else{'o{'}
  $lineas.Add($f.tabla_destino+' '+$padre+'--'+$hijo+' '+$t.nombre+' : '+$f.columna)
 }}
 $lineas.Add('legend bottom')
 $lineas.Add('  PK: clave primaria · FK: clave foránea · UQ: único · *: NOT NULL; sin *: admite NULL.')
 $lineas.Add('  ENUM y restricciones completas: diccionario-datos.md. Las líneas representan FK reales de MySQL.')
 $lineas.Add('  Verde: tablas presentes en la base habitual. Azul: tablas incorporadas por migraciones T3.')
 $lineas.Add('  Estructura final extraída de la instancia de pruebas; la base habitual conserva 6 tablas sin migrar.')
 if($resumen){$lineas.Add('  Vista resumida: solo PK/FK. El diagrama completo contiene las 134 columnas.')}
 $lineas.Add('endlegend');$lineas.Add('@enduml')
 return $lineas -join "`n"
}
Escribir 'modelo-datos-completo.puml' (Modelo $false)
Escribir 'modelo-datos-resumen.puml' (Modelo $true)

$md=[Collections.Generic.List[string]]::new()
$md.Add('# Diccionario de datos — Comedor Solidario T3')
$md.Add('');$md.Add("Modelo físico final: $($tablas.Count) tablas, $columnas columnas y $relaciones claves foráneas, obtenido con SELECT de information_schema y SHOW CREATE TABLE de MySQL $($meta.mysql). No se exportaron filas de usuarios ni donaciones. La estructura final está aplicada en la instancia de pruebas, no en la base habitual.")
$md.Add('');$md.Add('Los ENUM aparecen abreviados como ENUM en las imágenes para conservar legibilidad; aquí se muestran todos sus valores. Las reglas de propietario y rol se validan además en la aplicación, no se deducen solamente de una FK.')
foreach($t in $tablas){
 $md.Add('');$md.Add('## '+$t.nombre);$md.Add('')
 $md.Add('Motor: '+$t.motor+'. Intercalación: '+$t.collation+'.')
 $md.Add('');$md.Add('| Campo | Tipo real | Admite NULL | Claves | Valor predeterminado / extra |');$md.Add('|---|---|---|---|---|')
 foreach($c in $t.columnas){
  $clave=if($c.clave -eq 'PRI'){'PK'}else{''};if($c.nombre -in @($t.relaciones | ForEach-Object {$_.columna})){$clave+=' FK'}
  if((Unica $t $c.nombre) -and $c.clave -ne 'PRI'){$clave+=' UQ'}
  $defecto=if($null -eq $c.defecto){'Sin valor explícito / NULL si es nullable'}elseif($c.defecto -eq ''){"Cadena vacía"}else{$c.defecto}
  if($c.extra){$defecto+='; '+$c.extra};if($c.generada){$defecto+='; expresión: '+$c.generada}
  $md.Add('| `'+$c.nombre+'` | `'+$c.tipo+'` | '+$(if($c.nullable -eq 'YES'){'Sí'}else{'No'})+' | '+$clave.Trim()+' | '+$defecto+' |')
 }
 $md.Add('');$md.Add('**Índices y claves:**');$md.Add('')
 foreach($i in @($t.indices | Group-Object nombre)){
  $campos=($i.Group | Sort-Object {[int]$_.posicion} | ForEach-Object {$_.columna}) -join ', '
  $tipo=if($i.Name -eq 'PRIMARY'){'PK'}elseif([int]$i.Group[0].no_unico -eq 0){'UNIQUE'}else{'INDEX'}
  $md.Add('- `'+$i.Name+'`: '+$tipo+' (`'+$campos+'`).')
 }
 if($t.relaciones.Count){$md.Add('');$md.Add('**Claves foráneas:**');$md.Add('');foreach($f in $t.relaciones){$md.Add('- `'+$f.columna+'` → `'+$f.tabla_destino+'.'+$f.columna_destino+'` (`'+$f.nombre+'`). ON DELETE '+$f.al_eliminar+'; ON UPDATE '+$f.al_actualizar+'.')}}
 if($t.checks.Count){$md.Add('');$md.Add('**CHECK:**');$md.Add('');foreach($k in $t.checks){$md.Add('- `'+$k.nombre+'`: `'+$k.expresion+'`.')}}
}
Escribir 'diccionario-datos.md' ($md -join "`n")

$ddl=[Collections.Generic.List[string]]::new()
$ddl.Add('-- MODELO DE ESTRUCTURA, SIN DATOS. Generado con SHOW CREATE TABLE de MySQL.')
$ddl.Add('-- Para abrir como modelo: File > Import > Reverse Engineer MySQL Create Script en Workbench.')
$ddl.Add('-- No es una migración: no ejecutar sobre la base habitual con tablas existentes.')
$ddl.Add('-- No contiene DROP, INSERT, credenciales ni registros personales.')
$restantes=[Collections.Generic.List[object]]::new();$tablas | ForEach-Object {$restantes.Add($_)}
$hechas=[Collections.Generic.List[string]]::new()
while($restantes.Count){
 $lista=@($restantes | Where-Object {@($_.relaciones | Where-Object {$_.tabla_destino -notin $hechas}).Count -eq 0})
 if(-not $lista.Count){throw 'Ciclo de FK inesperado al ordenar el DDL'}
 foreach($t in $lista){$ddl.Add('');$ddl.Add($t.ddl+';');$hechas.Add($t.nombre);$null=$restantes.Remove($t)}
}
Escribir 'estructura-completa-para-modelo.sql' ($ddl -join "`n")

$cambios=[Collections.Generic.List[string]]::new()
$cambios.Add('# Contraste con la base habitual');$cambios.Add('');$cambios.Add('Consulta de solo lectura del 1 de diciembre de 2026. La base habitual tiene 6 tablas y el modelo final 15. No se aplicaron migraciones en la base habitual.');$cambios.Add('')
foreach($t in $tablas){
 $actual=$habitual.tablas | Where-Object nombre -eq $t.nombre
 if(-not $actual){$cambios.Add('- Tabla pendiente de incorporar: `'+$t.nombre+'`.');continue}
 foreach($c in $t.columnas){$a=$actual.columnas | Where-Object nombre -eq $c.nombre
  if(-not $a){$cambios.Add('- Columna pendiente de incorporar: `'+$t.nombre+'.'+$c.nombre+'` (`'+$c.tipo+'`).')}
  elseif($a.tipo -ne $c.tipo){$cambios.Add('- Tipo pendiente de ampliar: `'+$t.nombre+'.'+$c.nombre+'`: `'+$a.tipo+'` → `'+$c.tipo+'`.')}
 }
 foreach($a in $actual.columnas){if($a.nombre -notin $t.columnas.nombre){throw ('El esquema final omite una columna real: '+$t.nombre+'.'+$a.nombre)}}
}
$cambios.Add('');$cambios.Add('Orden de migración: `database/migracion_t3_logistica.sql`, después `database/migracion_t3_comedor_entregas.sql`. Aplicación manual con respaldo y Tomcat detenido. No ejecutar el instalador inicial ni este DDL de documentación sobre la base habitual.')
Escribir 'contraste-base-habitual.md' ($cambios -join "`n")
Write-Output "Generados modelo completo, resumen, diccionario, DDL y contraste: $($tablas.Count) tablas, $columnas columnas, $relaciones FK."
