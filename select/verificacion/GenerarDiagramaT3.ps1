$ErrorActionPreference='Stop'
$raiz=Split-Path $PSScriptRoot -Parent
$salida=Join-Path $raiz 'docs/diagrama-clases-t3-comedor-entregas'
$null=New-Item -ItemType Directory -Path $salida -Force
$clases=@(Get-Content (Join-Path $raiz 'docs/diagrama-clases-actualizado/clases-reales.json') -Raw -Encoding utf8 | ConvertFrom-Json)
$map=@{};foreach($c in $clases){$map[$c.simple]=$c}
function Guardar($nombre,$texto){[IO.File]::WriteAllText((Join-Path $salida $nombre),$texto,[Text.UTF8Encoding]::new($false))}
function Cabecera($titulo){return @('@startuml','skinparam dpi 180','skinparam shadowing false','skinparam backgroundColor white','skinparam defaultFontName SansSerif','skinparam defaultFontSize 11','skinparam classFontSize 11','skinparam classAttributeIconSize 0','skinparam classBackgroundColor #EAF1FC','skinparam classBorderColor #234977','skinparam classFontColor #122846','skinparam ArrowColor #244674','skinparam ArrowFontSize 10','skinparam nodesep 55','skinparam ranksep 70','hide circle','hide empty members',('title '+$titulo))}
function Declarar($nombre,$atributos,$operaciones){
 if(-not $map.ContainsKey($nombre)){throw "Clase inexistente: $nombre"}
 $c=$map[$nombre];$l=[Collections.Generic.List[string]]::new()
 $etiqueta=if($nombre -eq 'EntregaDAO'){' <<recepción y trazabilidad>>'}elseif($nombre -eq 'ConfiguracionDAO'){' <<configuración ADMIN>>'}elseif($nombre -like '*Service'){' <<servicio>>'}elseif($nombre -like '*DAO'){' <<DAO>>'}else{''}
 $l.Add('class '+$nombre+$etiqueta+' {')
 if($atributos){foreach($f in $c.campos){$st=if($f.modificadores -match 'static'){'{static} '}else{''};$l.Add('  {field} '+$st+'- '+$f.nombre+' : '+$f.tipo)}}
 foreach($op in $operaciones){
  $encontrados=@($c.metodos | Where-Object {$_.nombre -eq $op})
  if(-not $encontrados.Count){throw "Método inexistente: $nombre.$op"}
  foreach($m in $encontrados){$param=if($m.parametros.Count){'...'}else{''};$ret=if($m.constructor){''}else{' : '+$m.retorno};$st=if($m.modificadores -match 'static'){'{static} '}else{''};$l.Add('  {method} '+$st+'+ '+$m.nombre+'('+$param+')'+$ret)}
 }
 $l.Add('}');return $l
}
$seleccion=[ordered]@{
 Usuario=@('getComedorId','setComedorId');Comedor=@();Necesidad=@();Producto=@();
 Donacion=@();Campania=@();ResumenProducto=@('getEnvases20Litros','getLitrosRestantes');
 EntregaDAO=@('donaciones','decidir','recepcion','cancelar','acopio','incidencia','resolver','eventos','incidencias');
 PuntoAcopio=@();SolicitudRecojo=@();RutaRecojo=@();DetalleRutaRecojo=@();
 ResumenProductosService=@('resumir','buscar');
 LogisticaService=@('registrar','registrarMultiples','recojo','crearRuta','parada','estadoRuta','guardarDonador','cuenta');
 ConfiguracionDAO=@('listar','guardar','limite')
}
$l=[Collections.Generic.List[string]]::new();(Cabecera 'Comedor Solidario — Diagrama de clases T3 actualizado') | ForEach-Object {$l.Add($_)}
foreach($n in $seleccion.Keys){(Declarar $n ($map[$n].paquete -eq 'com.comedorsolidario.model') $seleccion[$n]) | ForEach-Object {$l.Add($_)}}
@(
 'Usuario "0..*" -- "0..1" Comedor : comedorId / cuenta asignada',
 'Usuario "1" -- "0..*" Donacion : donanteId / realiza',
 'Comedor "1" -- "0..*" Donacion : comedorId / recibe aportes',
 'Comedor "1" -- "0..*" Necesidad : comedorId / publica',
 'Comedor "1" -- "0..*" Campania : comedorId / organiza',
 'Producto "0..1" -- "0..*" Necesidad : productoId / referencia opcional',
 'ResumenProducto "0..*" o-- "0..*" Necesidad : necesidades / lista compartida',
 'PuntoAcopio "0..1" -- "0..*" Donacion : puntoAcopioId / entrega en acopio',
 'Donacion "1" -- "0..1" SolicitudRecojo : donacionId / si es RECOJO',
 'RutaRecojo "1" -- "0..*" DetalleRutaRecojo : rutaId / paradas',
 'SolicitudRecojo "1" -- "0..*" DetalleRutaRecojo : solicitudId / asignaciones históricas',
 'ResumenProductosService ..> ResumenProducto : calcula',
 'ResumenProductosService ..> Necesidad : agrupa',
 'LogisticaService ..> Donacion : registra y coordina',
 'LogisticaService ..> SolicitudRecojo : programa / recoge',
 'LogisticaService ..> RutaRecojo : gestiona rutas',
 'EntregaDAO ..> Donacion : evaluación / recepción / cancelación',
 'EntregaDAO ..> Usuario : verifica rol y comedor destinatario',
 'Usuario -[hidden]right-> Comedor',
 'Comedor -[hidden]right-> Necesidad',
 'Necesidad -[hidden]right-> Producto',
 'Donacion -[hidden]right-> Campania',
 'Campania -[hidden]right-> ResumenProducto',
 'ResumenProducto -[hidden]right-> EntregaDAO',
 'PuntoAcopio -[hidden]right-> SolicitudRecojo',
 'SolicitudRecojo -[hidden]right-> RutaRecojo',
 'RutaRecojo -[hidden]right-> DetalleRutaRecojo',
 'ResumenProductosService -[hidden]right-> LogisticaService',
 'LogisticaService -[hidden]right-> ConfiguracionDAO',
 'Usuario -[hidden]down-> Donacion',
 'Donacion -[hidden]down-> PuntoAcopio',
 'PuntoAcopio -[hidden]down-> ResumenProductosService'
) | ForEach-Object {$l.Add($_.Replace(' -- ',' -[norank]- ').Replace(' o-- ',' o-[norank]- ').Replace(' ..> ',' -[dashed,norank]-> '))}
$l.Add('legend bottom')
@(
 '  CAMBIOS DEL COMEDOR Y LAS ENTREGAS',
 '  Usuario.rol: ADMIN / DONADOR / COMEDOR. Usuario.comedorId asigna la cuenta a su comedor.',
 '  Solo el COMEDOR destinatario activo confirma la recepción, con cantidad, constancia y observaciones.',
 '  El ADMIN coordina; RECOGIDO no equivale a ENTREGADA. Una recepción PARCIAL abre incidencia.',
 '  ACOPIO exige ingreso y traslado registrados. El DONADOR solo cancela antes de programación o custodia.',
 '  Recepciones e incidencias son tablas consultadas como mapas: no existen beans independientes para ellas.',
 '  VALORES PERMITIDOS (String en Java; no se inventaron clases enum)',
 '  Donacion.estado: PENDIENTE / ACEPTADA / PROGRAMADA / ENTREGADA / RECHAZADA / CANCELADA / INCUMPLIDA.',
 '  modalidad: DIRECTA / ACOPIO / RECOJO. Recepción: TOTAL / PARCIAL. Incidencia: ABIERTA / RESUELTA.',
 '  Las asociaciones del modelo usan campos ID; el rombo blanco representa una lista de objetos compartidos.',
 '  Métodos (...) con parámetros abreviados. Se omiten accesores triviales y detalles técnicos secundarios.',
 '  Las operaciones CRUD están en los DAO reales, mostrados en el anexo de operaciones; no dentro de los beans.'
) | ForEach-Object {$l.Add($_)}
$l.Add('endlegend');$l.Add('@enduml');Guardar 'clases-t3-comedor-entregas.puml' ($l -join "`n")

$crud=[ordered]@{
 UsuarioDAO=@('registrar','listar','buscar','buscarEmail','actualizarPerfil','eliminar');
 ComedorDAO=@('guardar','listar','buscar','cambiarEstado','eliminar');
 NecesidadDAO=@('gestionarPropia','guardar','listar','buscar','cambiarEstado','eliminar');
 ProductoDAO=@('guardar','listar','listarActivos','buscar','cambiarEstado','eliminar');
 CampaniaDAO=@('guardar','listar','buscar','cambiarEstado','eliminar');
 DonacionDAO=@('registrar','listar','buscar','actualizar','cambiarVigencia','comprobarCupo');
 PuntoAcopioDAO=@('guardar','listar','buscar','estado','eliminar');
 SolicitudRecojoDAO=@('registrar','listar');RutaRecojoDAO=@('crear','listar');DetalleRutaRecojoDAO=@('listar');
 EntregaDAO=$seleccion.EntregaDAO;ConfiguracionDAO=$seleccion.ConfiguracionDAO;
 LogisticaService=$seleccion.LogisticaService;ResumenProductosService=$seleccion.ResumenProductosService
 LogisticaDAO=@('registrar','registrarMultiples','recojo','crearRuta','parada','estadoRuta','guardarDonador')
}
$a=[Collections.Generic.List[string]]::new();(Cabecera 'Comedor Solidario — Operaciones reales de gestión (anexo al modelo T3)') | ForEach-Object {$a.Add($_)}
$a.Add('left to right direction')
foreach($n in $crud.Keys){(Declarar $n $false $crud[$n]) | ForEach-Object {$a.Add($_)}}
$a.Add('LogisticaService --> LogisticaDAO : delega')
$a.Add('LogisticaDAO ..> DonacionDAO')
$a.Add('LogisticaDAO ..> SolicitudRecojoDAO')
$a.Add('LogisticaDAO ..> RutaRecojoDAO')
$a.Add('LogisticaDAO ..> EntregaDAO : autorización')
$a.Add('legend bottom')
$a.Add('  Estas operaciones se declaran en las clases indicadas. No son métodos de Usuario, Comedor o Donacion.')
$a.Add('  guardarDonador(...) conserva su nombre histórico y también gestiona cuentas COMEDOR creadas por ADMIN.')
$a.Add('  Los controladores reciben formularios; los DAO mantienen SQL parametrizado y comprobaciones transaccionales.')
$a.Add('  (...) abrevia parámetros; firmas completas de esta selección: firmas-metodos.md.')
$a.Add('endlegend');$a.Add('@enduml');Guardar 'operaciones-gestion-t3.puml' ($a -join "`n")

$md=[Collections.Generic.List[string]]::new();$md.Add('# Firmas de métodos mostrados en los diagramas');$md.Add('');$md.Add('Extraídas del código real, sin asignar operaciones DAO a los beans del modelo. Las vistas gráficas abrevian los parámetros para conservar legibilidad.');$md.Add('')
foreach($n in $crud.Keys){$md.Add('## '+$n);$md.Add('');$md.Add('Archivo: `'+($map[$n].archivo -replace '\\','/')+'`.');$md.Add('');foreach($m in $map[$n].metodos){if($m.nombre -in $crud[$n]){$md.Add('- `'+$m.nombre+'('+($m.parametros -join ', ')+') : '+$m.retorno+'`.')}};$md.Add('')}
Guardar 'firmas-metodos.md' ($md -join "`n")
Write-Output "Modelo T3: $($seleccion.Count) clases. Anexo de operaciones: $($crud.Count) clases. Todos los nombres de métodos validados contra el fuente."
