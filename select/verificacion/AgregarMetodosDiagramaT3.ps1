$ErrorActionPreference='Stop'
$raiz=Split-Path $PSScriptRoot -Parent
$destino=Join-Path $raiz 'docs/diagrama-clases-t3-con-metodos'
$null=New-Item -ItemType Directory -Path $destino -Force
$fuente=Get-Content (Join-Path $raiz 'docs/diagrama-clases-t3-comedor-entregas/clases-t3-comedor-entregas.puml') -Raw -Encoding utf8
$clases=@(Get-Content (Join-Path $raiz 'docs/diagrama-clases-actualizado/clases-reales.json') -Raw -Encoding utf8 | ConvertFrom-Json)
$map=@{};foreach($c in $clases){$map[$c.simple]=$c}
# Nombre del método conceptual | clase que ejecuta la operación | método real.
$operaciones=[ordered]@{
 Usuario=@('registrar|UsuarioDAO|registrar','listar|UsuarioDAO|listar','buscar|UsuarioDAO|buscar','actualizarPerfil|UsuarioDAO|actualizarPerfil','crearCuentaComedor|LogisticaService|guardarDonador','cambiarEstado|LogisticaService|cuenta','eliminar|UsuarioDAO|eliminar')
 Comedor=@('registrar|ComedorDAO|guardar','listar|ComedorDAO|listar','verDetalle|ComedorDAO|buscar','actualizar|ComedorDAO|guardar','cambiarEstado|ComedorDAO|cambiarEstado','eliminar|ComedorDAO|eliminar','aceptarDonacion|EntregaDAO|decidir','rechazarDonacion|EntregaDAO|decidir','confirmarRecepcion|EntregaDAO|recepcion','reportarIncidencia|EntregaDAO|incidencia')
 Necesidad=@('registrar|NecesidadDAO|guardar','listar|NecesidadDAO|listar','verDetalle|NecesidadDAO|buscar','actualizar|NecesidadDAO|guardar','gestionarNecesidadPropia|NecesidadDAO|gestionarPropia','cambiarEstado|NecesidadDAO|cambiarEstado','eliminar|NecesidadDAO|eliminar')
 Producto=@('registrar|ProductoDAO|guardar','listar|ProductoDAO|listar','listarActivos|ProductoDAO|listarActivos','verDetalle|ProductoDAO|buscar','actualizar|ProductoDAO|guardar','cambiarEstado|ProductoDAO|cambiarEstado','eliminar|ProductoDAO|eliminar')
 Donacion=@('registrar|LogisticaService|registrar','listar|DonacionDAO|listar','verDetalle|DonacionDAO|buscar','actualizarPendiente|DonacionDAO|actualizar','aceptar|EntregaDAO|decidir','rechazar|EntregaDAO|decidir','cancelar|EntregaDAO|cancelar','confirmarRecepcion|EntregaDAO|recepcion','consultarHistorial|DonacionDAO|historial','consultarTrazabilidad|EntregaDAO|eventos','cambiarVigencia|DonacionDAO|cambiarVigencia')
 Campania=@('registrar|CampaniaDAO|guardar','listar|CampaniaDAO|listar','verDetalle|CampaniaDAO|buscar','actualizar|CampaniaDAO|guardar','cambiarEstado|CampaniaDAO|cambiarEstado','eliminar|CampaniaDAO|eliminar')
 ResumenProducto=@('getCantidadTotal|ResumenProducto|getCantidadTotal','getNecesidades|ResumenProducto|getNecesidades','getEnvases20Litros|ResumenProducto|getEnvases20Litros','getLitrosRestantes|ResumenProducto|getLitrosRestantes')
 PuntoAcopio=@('registrar|PuntoAcopioDAO|guardar','listar|PuntoAcopioDAO|listar','verDetalle|PuntoAcopioDAO|buscar','actualizar|PuntoAcopioDAO|guardar','cambiarEstado|PuntoAcopioDAO|estado','eliminar|PuntoAcopioDAO|eliminar','registrarIngreso|EntregaDAO|acopio','registrarSalida|EntregaDAO|acopio')
 SolicitudRecojo=@('solicitar|SolicitudRecojoDAO|registrar','listar|SolicitudRecojoDAO|listar','aceptar|LogisticaService|recojo','programar|LogisticaService|recojo','marcarRecogido|LogisticaService|recojo','completarPorRecepcion|EntregaDAO|recepcion','rechazar|LogisticaService|recojo','cancelar|LogisticaService|recojo','registrarIncumplimiento|LogisticaService|recojo')
 RutaRecojo=@('planificar|LogisticaService|crearRuta','listar|RutaRecojoDAO|listar','agregarParada|LogisticaService|parada','quitarParada|LogisticaService|parada','reordenarParada|LogisticaService|parada','iniciar|LogisticaService|estadoRuta','completar|LogisticaService|estadoRuta','cancelar|LogisticaService|estadoRuta')
 DetalleRutaRecojo=@('listarParadas|DetalleRutaRecojoDAO|listar','asignarParada|LogisticaService|parada','cambiarOrden|LogisticaService|parada','quitarParada|LogisticaService|parada')
}
$matriz=[Collections.Generic.List[string]]::new()
$matriz.Add('# Correspondencia entre operaciones del diseño y código actual')
$matriz.Add('');$matriz.Add('Este es un modelo de clases de diseño con operaciones de negocio en cada entidad. Las operaciones delegadas NO se declaran actualmente en los beans Java: las ejecutan controladores, DAO y servicios. Algunas tienen un nombre conceptual más claro que el método compartido de implementación. No se modificó la aplicación para trasladarlas a los beans.');$matriz.Add('')
$matriz.Add('| Clase de diseño | Operación mostrada | Implementación real | Firma real |');$matriz.Add('|---|---|---|---|')
$cuenta=0
foreach($nombre in $operaciones.Keys){
 $c=$map[$nombre];if(-not $c){throw "No existe la entidad $nombre"}
 $lineas=[Collections.Generic.List[string]]::new();$lineas.Add('class '+$nombre+' <<diseño de dominio>> {')
 foreach($f in $c.campos){$st=if($f.modificadores -match 'static'){'{static} '}else{''};$lineas.Add('  {field} '+$st+'- '+$f.nombre+' : '+$f.tipo)}
 foreach($spec in $operaciones[$nombre]){
  $p=$spec.Split('|');$m=@($map[$p[1]].metodos | Where-Object {$_.nombre -eq $p[2]})
  if(-not $m.Count){throw "No existe el respaldo $($p[1]).$($p[2])"}
  $primero=$m[0];$argumentos=if($primero.parametros.Count){'...'}else{''}
  $lineas.Add('  {method} + '+$p[0]+'('+$argumentos+') : '+$primero.retorno)
  foreach($firma in $m){$matriz.Add('| '+$nombre+' | `'+$p[0]+'` | `'+$p[1]+'.'+$p[2]+'` | `'+$firma.nombre+'('+($firma.parametros -join ', ')+') : '+$firma.retorno+'` |')}
  $cuenta++
 }
 $lineas.Add('}')
 $patron='(?ms)^class '+[regex]::Escape($nombre)+'(?: <<[^>]+>>)? \{\r?\n.*?^\}'
 if([regex]::Matches($fuente,$patron).Count -ne 1){throw "Bloque ambiguo: $nombre"}
 $bloque=$lineas -join "`n"
 $fuente=[regex]::Replace($fuente,$patron,[Text.RegularExpressions.MatchEvaluator]{param($m) $bloque})
}
$fuente=$fuente.Replace('title Comedor Solidario — Diagrama de clases T3 actualizado',"title Comedor Solidario — Clases de diseño T3 con operaciones de negocio`ncaption Operaciones dentro de cada entidad; implementadas mediante controladores, servicios y DAO.")
$fuente=$fuente.Replace('  Se omiten accesores triviales y detalles técnicos secundarios.','  Se omiten accesores triviales y detalles técnicos secundarios.')
$fuente=$fuente.Replace('  Las operaciones CRUD están en los DAO reales, mostrados en el anexo de operaciones; no dentro de los beans.','  MODELO DE DISEÑO: las operaciones de las entidades son responsabilidades delegadas; no métodos actuales de los beans Java.')
$fuente=$fuente.Replace('  Métodos (...) con parámetros abreviados. Se omiten accesores triviales y detalles técnicos secundarios.','  (...) abrevia parámetros. La correspondencia exacta de cada operación con el código está en correspondencia-metodos.md.')
$fuente=$fuente.Replace('  Usuario.rol: ADMIN / DONADOR / COMEDOR. Usuario.comedorId asigna la cuenta a su comedor.','  Usuario.rol: ADMIN / DONADOR / COMEDOR. Usuario.comedorId se asigna al crear la cuenta COMEDOR y se conserva.')
$fuente=$fuente.Replace('  Las asociaciones del modelo usan campos ID; el rombo blanco representa una lista de objetos compartidos.','  CRUD general: ADMIN. COMEDOR: solo sus necesidades y aportes. La recepción final nunca corresponde al DONADOR.')
$matriz.Add('');$matriz.Add('## Condiciones que se conservan');$matriz.Add('')
@(
 'registrar y actualizar pueden usar guardar: ID cero crea; ID existente edita. Eliminar solo se permite si no hay referencias y el registro no está protegido.',
 'crearCuentaComedor se resuelve mediante guardarDonador, nombre histórico del servicio. Solo ADMIN crea esa cuenta y asigna un comedor; el rol/asignación no se cambian en cuentas existentes.',
 'aceptar/rechazar usan decidir con aceptar=true/false y motivo. confirmarRecepcion usa recepcion con cantidad real, constancia y observaciones; requiere COMEDOR destinatario activo.',
 'registrarIngreso/registrarSalida de PuntoAcopio usan acopio con salida=false/true sobre una donación destinada a ese punto. No son entradas de inventario ni una tabla EnvioDonacion.',
 'Las operaciones de SolicitudRecojo usan recojo con la acción aceptar, programar, recoger, rechazar, cancelar o incumplir. completarPorRecepcion usa recepcion del comedor; no permite que ADMIN cierre por su cuenta.',
 'Las operaciones de RutaRecojo usan estadoRuta con EN_PROCESO, COMPLETADA o CANCELADA; completar exige solicitudes ya cerradas. Asignar/quitar/reordenar paradas usa parada, respetando el estado de la ruta, orden, fecha y responsable.',
 'ResumenProducto muestra cuatro getters realmente declarados en ese bean; los otros métodos de las entidades son operaciones conceptuales delegadas.',
 'El donador solo cancela su propio aporte antes de programación/custodia. Los cambios administrativos de estado mantienen sus restricciones y auditoría.'
) | ForEach-Object {$matriz.Add('- '+$_)}
[IO.File]::WriteAllText((Join-Path $destino 'clases-t3-con-metodos.puml'),$fuente,[Text.UTF8Encoding]::new($false))
[IO.File]::WriteAllText((Join-Path $destino 'correspondencia-metodos.md'),($matriz -join "`n"),[Text.UTF8Encoding]::new($false))
Write-Output "Actualizadas las 11 entidades con $cuenta operaciones de negocio respaldadas en el código."
