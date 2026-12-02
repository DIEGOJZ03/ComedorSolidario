# Arquitectura MVC real de Comedor Solidario

## Archivos para el informe

- `arquitectura-mvc-t3.puml`: diagrama UML de componentes y despliegue. Diferencia las vistas JSP, los controladores Servlet y Spring MVC, el modelo, los DAO/JDBC, MySQL y el empaquetado Maven para Tomcat.
- `arquitectura-mvc-t3.png`: imagen del diagrama anterior, 2821 × 3731 píxeles.
- `secuencia-registro-donacion-t3.puml`: ejemplo detallado de petición y respuesta para registrar una donación, con opciones ACOPIO y RECOJO.
- `secuencia-registro-donacion-t3.png`: imagen de la secuencia, 3733 × 5952 píxeles.

Los PNG se generan directamente desde PlantUML a 180 dpi, con fondo blanco. Para el informe, usar el primer diagrama en la sección de arquitectura y la secuencia como figura de explicación del caso de uso o anexo. Insertar el archivo PNG original, no una captura de la vista previa del chat. La secuencia es extensa para conservar los pasos reales de transacción y respuesta.

## Qué está implementado

El proyecto es un WAR Maven para Apache Tomcat 10.1. Los controladores originales extienden `BaseServlet`, que a su vez extiende `HttpServlet`. Se registran con `@WebServlet`. Para responder, `BaseServlet.vista` realiza un forward a JSP y `BaseServlet.ir` redirige al navegador. Las vistas no acceden directamente a MySQL.

Spring MVC sí está integrado: `web/WEB-INF/web.xml` declara `DispatcherServlet` con nombre `logistica`, cargado al iniciar, y sus tres prefijos de URL. `LogisticaConfig` activa MVC, detecta los componentes de logística y crea un `InternalResourceViewResolver` para `/views/logistica/*.jsp`. `LogisticaController` usa `@Controller`, `@GetMapping`, `@PostMapping` y recibe `LogisticaService` por constructor. La dependencia directa es `spring-webmvc:6.2.19`.

El registro inicial de una donación **sigue siendo un flujo Servlet**: `DonacionServlet` crea `new LogisticaService()` directamente. Esa instancia no se inyecta por Spring. La posterior gestión de solicitudes, rutas y puntos sí utiliza el controlador Spring. Los diagramas muestran esta convivencia y no presentan toda la aplicación como Spring MVC.

La lógica no está concentrada en una única capa de servicios: el controlador valida la entrada con `ValidacionUtil`, el servicio incluye reglas de fecha y transición, y los DAO contienen comprobaciones que necesitan la transacción y el bloqueo de registros. Algunos controladores también consultan o modifican datos mediante DAO directamente. `ResumenProductosService` calcula agrupaciones y totales del catálogo, pero no participa en el registro de donaciones.

## Recorrido del registro

1. El navegador solicita `/donante/donaciones/nueva`. `SeguridadFilter` comprueba sesión, rol y cuenta activa. `DonacionServlet` carga comedores, perfil y acopios y muestra `web/views/donante/realizar-donacion.jsp`.
2. El formulario envía un POST con token CSRF. El filtro valida acceso y token; `DonacionServlet.post` valida los datos y construye `Donacion`, además de `SolicitudRecojo` si corresponde.
3. `LogisticaService.registrar` delega en `LogisticaDAO.registrar`. Este coordina `DonacionDAO.registrar` y, para RECOJO, `SolicitudRecojoDAO.registrar` dentro de `JdbcDAO.transaccion`.
4. `ConexionBD.getConnection` obtiene una conexión mediante `DriverManager`. `JdbcDAO` usa `PreparedStatement` con parámetros. Se comprueban perfil, estado, cupo de dos aportes y, si corresponde, vigencia del acopio. El alta exige un comedor activo.
5. Se confirma con commit si todo termina correctamente; una excepción dentro de la transacción provoca rollback. No queda una donación separada si falla su solicitud de recojo.
6. El Servlet responde HTTP 302 hacia `/donante/donaciones`. El navegador realiza otro GET; `DonacionDAO.listar` recupera los datos y se realiza un forward a `web/views/donante/mis-donaciones.jsp`. El navegador recibe HTML con el listado y el mensaje.

## Trazabilidad con los archivos revisados

Las rutas son relativas a la carpeta que contiene `pom.xml`.

| Representación | Archivo real |
| --- | --- |
| Compilación Java 21, WAR y dependencias | `pom.xml` |
| Filtro y registro del DispatcherServlet | `web/WEB-INF/web.xml` |
| Sesión, cuenta, roles y CSRF | `src/java/com/comedorsolidario/filter/SeguridadFilter.java` |
| Entrada GET/POST del ejemplo | `src/java/com/comedorsolidario/controller/DonacionServlet.java` |
| Forward, redirección y manejo común de errores | `src/java/com/comedorsolidario/controller/BaseServlet.java` |
| Paneles existentes | `src/java/com/comedorsolidario/controller/AdminDashboardServlet.java`, `DonadorDashboardServlet.java` y sus JSP |
| Gestión Servlet de donaciones | `src/java/com/comedorsolidario/controller/AdminDonacionServlet.java` |
| Configuración Spring | `src/java/com/comedorsolidario/config/LogisticaConfig.java` |
| Controlador Spring de logística | `src/java/com/comedorsolidario/controller/logistica/LogisticaController.java` |
| Servicio compartido | `src/java/com/comedorsolidario/service/logistica/LogisticaService.java` |
| Lógica del catálogo | `src/java/com/comedorsolidario/service/ResumenProductosService.java` |
| Registro compuesto | `src/java/com/comedorsolidario/dao/LogisticaDAO.java` |
| Cupo y alta de donación | `src/java/com/comedorsolidario/dao/DonacionDAO.java` |
| Alta de solicitud | `src/java/com/comedorsolidario/dao/SolicitudRecojoDAO.java` |
| PreparedStatement, ResultSet y transacciones | `src/java/com/comedorsolidario/dao/JdbcDAO.java` |
| Conexión existente | `src/java/com/comedorsolidario/util/ConexionBD.java` |
| JavaBeans y proyección del catálogo | `src/java/com/comedorsolidario/model/*.java` |
| Formulario y respuesta del ejemplo | `web/views/donante/realizar-donacion.jsp`, `mis-donaciones.jsp` |
| Vistas gestionadas por Spring | `web/views/logistica/*.jsp` |

La figura principal es una vista de arquitectura con clases representativas y grupos de clases reales. No pretende listar cada método ni cada Servlet; para eso se conserva `clases-completas.puml`. Las clases JDBC y de Spring mencionadas son componentes de esas bibliotecas, no nuevas clases del proyecto. No se muestran credenciales.

## Verificación de esta entrega

Se revisaron fuentes reales, se validó la sintaxis con PlantUML 1.2025.4 y se inspeccionaron ambos PNG. Solo se añadieron estos cinco archivos de documentación. No se modificó código de aplicación, configuración, SQL, funcionalidades ni datos. No fue necesario ejecutar una migración o repetir las pruebas funcionales para generar los diagramas.
