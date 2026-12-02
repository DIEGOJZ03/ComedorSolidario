# Rol COMEDOR y cierre verificable de entregas

Actualización: 2 de diciembre de 2026. Amplía la versión de Frankyoel conservando Maven WAR, JSP, Servlets, Spring MVC, JDBC/DAO y los CRUD existentes.

La ampliación posterior de responsables permite también a un DONADOR gestionar el comedor al que ADMIN lo asigne como responsable, conservando sus funciones personales. COMEDOR se muestra como Encargado del comedor y sigue siendo exclusivo. Aplicar además `migracion_t3_responsables.sql`; ver [responsables y acceso combinado](RESPONSABLES_COMEDOR.md) y [verificación actual](VERIFICACION_RESPONSABLES.md). Las reglas de recepción de esta guía se mantienen: nadie confirma una donación propia.

## Funciones por rol y rúbrica

| Rol / criterio | Implementación y recorrido |
|---|---|
| ADMIN: configuración | `/admin/configuracion`: consulta y modifica máximo de donaciones activas (1–100) y máximo por lote (1–5 y nunca mayor al activo). Se conservan autor y fecha del último cambio. El límite se comprueba en la transacción DAO y se refleja en el formulario del donador. |
| ADMIN: usuarios | `/admin/usuarios`: crea DONADOR o COMEDOR; asigna un comedor activo a la cuenta COMEDOR, edita contacto, consulta y desactiva/reactiva con motivo. ADMIN está protegido. Las cuentas con historial no se eliminan; las cuentas de comedor creadas por ADMIN tienen auditoría y se desactivan. El rol y el comedor de una cuenta existente no se cambian por trazabilidad: se crea otra cuenta y se desactiva la anterior. No hay registro público como COMEDOR. |
| ADMIN: CRUD | Se conservan Comedores, Necesidades, Productos, Campañas, Donaciones y Puntos de acopio. Se comprobó la carga de sus pantallas y el ciclo CRUD de Productos por HTTP; también el alta/edición/desactivación de COMEDOR. Recojos, rutas y entregas usan transiciones y conservan historial, no borrado arbitrario. |
| DONADOR: proceso completo | Registro y perfil existentes → seleccionar comedor/producto/modalidad → registrar → consultar evaluación y coordinación → ver constancia final e incidencias. Puede cancelar un aporte propio PENDIENTE/ACEPTADO antes de programación o custodia, dejando motivo. No acepta ni confirma recepciones. |
| COMEDOR: proceso completo | Inicio de sesión → panel de su comedor → registrar/listar/ver/editar/desactivar/reactivar/eliminar necesidades propias sin dependencias → aceptar/rechazar aportes destinados a su comedor → confirmar recepción real → informar incidencias y consultar su resolución. |

COMEDOR tiene una barra propia debajo de la cabecera: Panel del comedor, Necesidades y Donaciones. La barra permanece adherida a la parte superior al desplazarse y vuelve a su posición inicial al subir. El panel conserva indicadores y avisos; se retiraron el tutorial y los accesos repetidos del pie. El panel muestra ofertas por revisar, aportes por confirmar, recepciones registradas y problemas abiertos; sus avisos enlazan a las tareas correspondientes. Los avisos se calculan con datos reales al cargar la página; no son notificaciones push ni mensajes enviados fuera del sistema. ADMIN conserva su barra y los paneles ADMIN/DONADOR mantienen sus funciones anteriores.

## Formularios y catálogo compartido

Todas las altas de cuentas (registro público y formulario de ADMIN para DONADOR/COMEDOR) muestran Contraseña y Repite la contraseña, una debajo de la otra. Ambas son obligatorias, deben coincidir y admitir entre 8 y 128 caracteres. `crearPassword.tag` y la validación del navegador se comparten; `ValidacionUtil.passwordConfirmada` aplica la comprobación en el servidor incluso sin JavaScript. No se exige una nueva contraseña al editar datos de una cuenta existente.

El campo Comedor asignado solo aparece para COMEDOR. El motivo de estado solo se solicita al desactivar/reactivar una cuenta existente y se conserva en su historial.

Necesidades del comedor ofrece una lista de 18 productos básicos mediante `CatalogoNecesidadesService`: arroz, azúcar, aceite, agua, lentejas, frejoles, menestras, fideos, avena, harina, sal, quinua, papa, cebolla, zanahoria, leche fresca, leche evaporada y conservas. Arroz/azúcar y los demás secos/verduras usan kg; agua, aceite y leche fresca usan litros; leche evaporada/conservas usan unidades. Se reutiliza el ID de un producto registrado si coincide; cuando no existe, la necesidad guarda su nombre/unidad y mantiene la referencia opcional producto_id nula. `ProductoDAO.listarReferencias` solo consulta: no crea ni modifica productos al abrir esta pantalla y respeta las bajas administrativas. Se conservan también los productos personalizados activos. El servidor vuelve a resolver nombre/unidad para evitar valores manipulados. El campo manual solo aparece al elegir Otro producto. Se mantienen los límites de 500 para cantidades físicas y 5.000 para soles. Una necesidad activa se publica para el administrador y los donadores, sin simular una solicitud privada ni una aprobación adicional.

## Seguimiento entendible de entregas

`ResumenEntregasService` agrupa las donaciones de la cuenta en Por revisar, En coordinación, Por confirmar, Recibidas y Cerradas. Cada tarjeta explica el siguiente paso y diferencia oferta, coordinación y recepción real. Las incumplidas permanecen en Cerradas. Los filtros y formularios se dirigen a los controladores; no enlazan directamente a JSP internos.

La recepción se ofrece únicamente para aportes aceptados/programados: en entrega directa, cuando el responsable confirma que llegó; en RECOJO, después de RECOGIDO; en ACOPIO, después de ingreso y salida física registrados por ADMIN. La transacción DAO vuelve a comprobar estas reglas. El formulario pide cantidad real, referencia de constancia, observaciones y confirmación física, y muestra una confirmación antes de guardar. No permite al donador confirmar la entrega.

Recepciones muestra cantidades recibidas y constancias. Es un registro de ingresos, **no un inventario de existencias disponibles**: el programa no descuenta consumo ni registra salidas del almacén. Las entregas históricas sin constancia se identifican como tales. Las cantidades, constancias, problemas y respuestas del administrador se consultan dentro de cada donación. El botón rojo ¿Tuviste algún incidente? despliega el formulario para reportar el problema. Se retiraron las pantallas separadas del menú COMEDOR: sus URL anteriores redirigen a filtros de Donaciones para conservar enlaces existentes. ADMIN mantiene su gestión de incidencias.

Los ajustes de interfaz y catálogo reutilizan el esquema COMEDOR. La vinculación posterior de responsables sí requiere `migracion_t3_responsables.sql`, que añade `comedores.responsable_id` sin borrar datos. No se agregaron dependencias Maven ni se modificaron credenciales.

## Por qué cambia la entrega

El ofrecimiento del donador y la coordinación administrativa no prueban la recepción. El cierre lo declara una cuenta COMEDOR activa, vinculada al comedor destinatario activo. Se guarda una única constancia por donación con receptor, fecha, cantidad declarada, cantidad realmente recibida, unidad, referencia de acta/cargo y observaciones. El formulario exige declarar la recepción física. El acta/cargo se conserva fuera del sistema; escribir su referencia no verifica automáticamente su autenticidad. Este mecanismo mejora la trazabilidad y separación de responsabilidades; no garantiza que dos personas no puedan mentir o compartir sus credenciales.

### DIRECTA
Donador registra → COMEDOR evalúa (o ADMIN acepta como antes) → COMEDOR recibe físicamente y registra constancia. Solo entonces se asignan ENTREGADA y fecha_entrega. ADMIN ya no puede usar el antiguo botón para marcarla entregada.

### ACOPIO
Donador selecciona acopio → se acepta el aporte → ADMIN registra ingreso físico con cargo/responsable en observaciones (evento EN_ACOPIO) → ADMIN registra salida hacia el comedor con referencia de traslado (EN_TRASLADO) → COMEDOR confirma la recepción con su constancia. La donación queda PROGRAMADA durante la custodia. No se permite salida sin ingreso, duplicar pasos, cancelar después de custodia ni recepción sin traslado.

### RECOJO
Donación y solicitud se registran juntas → evaluación → ADMIN programa fecha/horario/responsable → ADMIN confirma RECOGIDO con cargo/referencia y responsable en observaciones → COMEDOR registra cantidad y constancia. Esta última operación cambia solicitud a COMPLETADO y donación a ENTREGADA en una sola transacción. ADMIN no puede ejecutar la antigua acción completar. Una ruta solo se completa cuando sus solicitudes están cerradas; un recojo físicamente recogido sigue pendiente de recepción del comedor.

### Cantidad parcial e incidencias
Se permite una recepción definitiva por donación: cantidad mayor que cero, hasta dos decimales y sin exceder lo ofrecido. Si es menor, la constancia dice PARCIAL, la donación se cierra como ENTREGADA por esa cantidad y se abre una incidencia. El faltante queda visible; no se simula una entrega TOTAL. ADMIN registra el resultado de la revisión y cierra la incidencia; el comedor y donador consultan la resolución. Si después se acuerda otro aporte, se registra otra donación para conservar ambas constancias. No se suman recepciones parciales sucesivas en una misma donación.

Si no se recibió nada, el comedor reporta una incidencia sin inventar una cantidad o una recepción. Resolver una incidencia no marca automáticamente la donación como entregada, ni decide automáticamente que el donador incumplió. ADMIN puede gestionar un rechazo/cancelación/incumplimiento previo a custodia desde los módulos existentes. Después de custodia se conserva el expediente y se documenta la revisión. No hay SMS, DNI, GPS, georruteo ni pagos externos.

Las entregas históricas siguen existiendo con su fecha anterior. Se identifican expresamente como anteriores a las constancias; la migración no fabrica receptores ni actas retroactivas. Las necesidades expresan pedidos, no inventario: no se descuentan automáticamente porque las donaciones actuales no tienen una relación estructurada con una necesidad concreta.

## Activación manual en la base habitual

La aplicación no ejecuta migraciones al arrancar. Hasta aplicar la ampliación, esta versión necesita columnas/tablas que la base anterior no tiene.

1. Detener Tomcat en NetBeans y respaldar `comedor_solidario` desde Workbench, Server → Data Export (estructura y datos).
2. Si todavía no se aplicó logística T3, abrir y ejecutar completo `database/migracion_t3_logistica.sql`. Si ya está aplicada, continuar con el siguiente archivo. No volver a ejecutar el instalador inicial.
3. En Workbench, File → Open SQL Script, abrir `database/migracion_t3_comedor_entregas.sql`. Confirmar la conexión y esquema correctos, seleccionar todo y ejecutar con el rayo de ejecutar selección/todo. Revisar Action Output: sin errores.
4. Refrescar Schemas. Deben existir `configuracion`, `recepciones_donacion`, `incidencias_entrega`; `usuarios` incorpora `comedor_id` y rol COMEDOR. El script es repetible y no borra datos. DDL de MySQL hace commit implícito: si falla, corregir el error y repetir con la aplicación detenida.
5. Conservar las credenciales Java. La cuenta de la aplicación necesita SELECT/INSERT/UPDATE/DELETE en las tablas nuevas; si sus permisos ya cubren `comedor_solidario.*`, no se cambia nada. No necesita permiso ALTER para usar el programa.
6. Abrir el proyecto Maven existente `ComedorSolidario-yoel` en NetBeans, JDK 21 o superior y Apache Tomcat 10.1. Clean and Build (Shift+F11), luego Run (F6). El WAR correcto se genera en `target/ComedorSolidario.war`; no desplegar el antiguo de `dist`.
7. Entrar con ADMIN → Usuarios → Crear usuario → rol COMEDOR → seleccionar comedor → indicar correo, teléfono y contraseña inicial que usará el encargado. Guardar. No se crea una cuenta ni contraseña de comedor automáticamente.
8. Cerrar sesión y entrar con esa cuenta: debe abrir `/comedor/dashboard` y mostrar únicamente sus donaciones y necesidades.

Consultas opcionales de lectura en Workbench:

```sql
USE comedor_solidario;
SHOW COLUMNS FROM usuarios;
SELECT clave,valor,actualizado_por,fecha FROM configuracion;
SELECT u.id,u.nombre,u.rol,u.comedor_id,c.nombre AS comedor
FROM usuarios u LEFT JOIN comedores c ON c.id=u.comedor_id;
SELECT r.*,u.nombre AS receptor FROM recepciones_donacion r
JOIN usuarios u ON u.id=r.receptor_id;
```

## Guion de demostración para el profesor

1. ADMIN crea dos cuentas COMEDOR para comedores distintos. DONADOR publica un aporte DIRECTA para el primero.
2. Primer COMEDOR ve el aporte, lo acepta y registra recepción de 2 de 3 kg, acta `ACTA-DEMO-001` y motivo de diferencia. Confirmar la casilla de recepción física.
3. Comprobar que aparece PARCIAL, receptor, fecha y cantidad; se abre una incidencia. Segundo COMEDOR no debe ver esa donación ni poder modificarla cambiando su ID.
4. DONADOR consulta Entregas y cancelaciones: ve su constancia y la incidencia, sin botón para confirmar entrega. ADMIN resuelve la incidencia explicando el acuerdo.
5. Repetir un aporte RECOJO: antes de RECOGIDO, el comedor no puede recibirlo. ADMIN programa y registra el recojo físico. COMEDOR confirma y cambia conjuntamente a COMPLETADO/ENTREGADA.
6. Repetir ACOPIO: ADMIN registra ingreso y salida; COMEDOR recibe al final. Intentar salida antes de ingreso debe rechazarse.
7. DONADOR publica y cancela otro aporte antes de programación; queda CANCELADA con motivo. Intentar cancelar tras programación o custodia debe rechazarse.
8. COMEDOR registra una necesidad, la edita/desactiva/reactiva y elimina solo un registro de prueba sin dependencias. ADMIN cambia límites y verifica que se aplican a nuevas altas.

## Arquitectura y archivos

Modelo: `Usuario` ahora incluye comedorId; se conservan `Donacion`, `Necesidad` y demás entidades. Recepciones, eventos, incidencias y configuración se consultan mediante mapas JDBC; no se inventaron beans que no existen. Controladores nuevos: `PortalComedorServlet`, `EntregaServlet`, `ConfiguracionServlet`, todos derivados de `BaseServlet`. Vistas: `web/views/comedor/`, `web/views/entregas/listar.jsp`, `web/views/admin/configuracion.jsp`. Los JSP solo presentan datos y formularios; la persistencia está en DAO y todas las entradas usan PreparedStatement.

`EntregaDAO` conserva las reglas que requieren comprobar propietario, estado y bloqueos dentro de la transacción. `NecesidadDAO.gestionarPropia` comprueba asignación y pertenencia en la misma conexión que escribe. `LogisticaDAO` mantiene las transacciones existentes y niega el cierre administrativo final. `ConfiguracionDAO` conserva los límites en MySQL. `SeguridadFilter` revisa cuenta/rol/comedor en cada petición, protege /comedor/* y CSRF. Las nuevas pantallas usan MVC con Servlets; Spring MVC sigue implementado realmente en `LogisticaController`, `LogisticaConfig` y DispatcherServlet de logística. No se ha convertido toda la aplicación a Spring.

No se agregaron dependencias Maven. Se conserva `pom.xml` y la conexión `ConexionBD` sin cambiar credenciales. `historial_donacion.administrador_id` mantiene su nombre por compatibilidad; ahora identifica al actor real (ADMIN/COMEDOR/DONADOR). La pantalla muestra el nombre y rol actual. Las cuentas administradas no pueden cambiar de rol ni de comedor, para preservar el significado de los registros.

Diagrama de esta ampliación: `docs/roles-entregas-t3.puml`. Se complementa con los diagramas previos; sus imágenes antiguas no muestran estas tablas/roles nuevos.

## Pruebas de esta versión

Compilación de esta revisión: `mvn package`, correcta. Maven conserva la configuración previa que omite pruebas Surefire; las siguientes se ejecutaron expresamente fuera de Maven.

`verificacion/VerificarComedorEntregas.java http`: **179 verificaciones satisfactorias** con MySQL 8.4 en puerto 3308 y Apache Tomcat 10.1.60 en 18080. Conserva las 113 verificaciones anteriores y añade confirmación de contraseña en servidor, formularios de alta, catálogo y persistencia de producto_id, conservación del formulario tras errores, permisos de las nuevas secciones, filtros, rutas renderizadas, estados de coordinación y recepción, cancelación bajo custodia y clasificación de incumplidas, menú concentrado, filtros de aceptadas/problemas, referencias básicas sin escrituras automáticas, unidades del servidor y conservación del producto_id opcional. La comprobacion de distribucion añade el ciclo de donacion desde los formularios DONADOR/ADMIN hasta la recepcion COMEDOR. Ver [VERIFICACION_EQUIPO_LIMPIO.md](VERIFICACION_EQUIPO_LIMPIO.md). El registro anterior del ajuste visual se conserva en [VERIFICACION_PORTAL_COMEDOR.txt](VERIFICACION_PORTAL_COMEDOR.txt).

Se inspeccionaron las pantallas en navegador y se guardó una recepción parcial desde el formulario, comprobando su constancia e incidencia. No se migró ni escribió en la base habitual. Se verificó Maven y el despliegue real en Tomcat 10.1 y se conservó `nbactions.xml`; no se automatizó una nueva ejecución interactiva F6 desde NetBeans en esta revisión.

Para repetir en una instancia desechable ya instalada con T2/T3, con Tomcat 18080 apuntando al mismo MySQL 3308:

```powershell
$env:CS_DB_URL='jdbc:mysql://127.0.0.1:3308/comedor_solidario?sslMode=DISABLED&allowPublicKeyRetrieval=true'
$env:CS_DB_USER='root'
$env:CS_DB_PASSWORD=''
java --class-path 'target/classes;target/ComedorSolidario/WEB-INF/lib/*' verificacion/VerificarComedorEntregas.java http
```

El verificador crea únicamente datos ficticios en 3308 y contiene una guarda que impide usar la URL habitual. No cambiar esa guarda. Aplica la ampliación SQL solo en esa instancia. No usar los verificadores anteriores como evidencia del nuevo cierre: los que esperan confirmación por ADMIN pertenecen al flujo anterior; este verificador comprueba el cierre actual por COMEDOR.
