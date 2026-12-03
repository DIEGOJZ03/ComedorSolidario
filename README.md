# Comedor Solidario — Arquitectura, Roles, CRUD y Rutas

Aplicación web Java (Jakarta EE / Tomcat 10.1 / MySQL) para coordinar comedores comunitarios, necesidades, campañas, donaciones, entregas y logística de acopio/recojo.

> **Guías complementarias de instalación y ejecución:**
> - Instalación en otro equipo y credenciales: [docs/EJECUTAR_EN_OTRO_EQUIPO.md](docs/EJECUTAR_EN_OTRO_EQUIPO.md)
> - Activación y pruebas de logística T3: [docs/EJECUCION_Y_PRUEBAS_MANUALES_T3.md](docs/EJECUCION_Y_PRUEBAS_MANUALES_T3.md)
> - Responsables y acceso combinado al comedor: [docs/RESPONSABLES_COMEDOR.md](docs/RESPONSABLES_COMEDOR.md)
> - Diagrama de base de datos: [docs/base-datos-t3.svg](docs/base-datos-t3.svg)

---

## 1. Cómo funcionan los CRUD en el proyecto

Todos los módulos CRUD siguen el flujo **GET para consultar/mostrar formulario** y **POST para mutar estado**, protegidos por `SeguridadFilter` (sesión, rol y token `csrf`).

- **Listado (`/admin/<modulo>`)**: consulta registros vía DAO y los renderiza con JSTL (`<c:forEach>`, `<c:out>`) en `web/views/admin/<modulo>/listar.jsp`.
- **Formulario (`/admin/<modulo>/formulario`)**: sin `?id` prepara un registro nuevo; con `?id=...` carga el existente para editar.
- **Detalle (`/admin/<modulo>/detalle`)**: muestra la ficha completa del registro por ID.
- **Acciones por `POST`** (parámetro `accion`):
  - `guardar`: valida entradas con `ValidacionUtil` y ejecuta `INSERT` o `UPDATE` parametrizado.
  - `estado`: operación **reversible** (`UPDATE` de `estado` o `activo`) para desactivar/reactivar sin perder relaciones históricas.
  - `eliminar`: operación **irreversible** (`DELETE` físico en MySQL mediante `JdbcDAO.eliminarRegistro`). Si existen claves foráneas relacionadas (sin borrado en cascada), MySQL rechaza el `DELETE` y se informa al usuario sin ocultar el error.

| Entidad | Crear y consultar | Actualizar | Desactivar / Eliminar |
| --- | --- | --- | --- |
| **Comedores** | Formulario, listado, detalle y foto (`/foto-comedor`) | Datos, ubicación (Lima/Callao), responsable y foto | Estado reversible; `DELETE` solo sin necesidades, donaciones ni campañas |
| **Necesidades** | Formulario, listado y detalle | Producto opcional, cantidad, unidad, prioridad y descripción | Estado reversible; `DELETE` si no tiene relaciones |
| **Usuarios** | Crear `DONADOR`, `DONADOR_ENCARGADO` o `COMEDOR`, listar y ver | Datos personales, rol/comedor asignado y estado | Estado reversible con motivo; `DELETE` solo `DONADOR` sin donaciones (`ADMIN` protegido) |
| **Donaciones** | Crear a nombre de un donador, listar (activas/inactivas) y ver | Datos si está activa y pendiente; avance o cierre administrativo | Vigencia (`activo`) reversible; `DELETE` físico incluyendo historial |
| **Productos** | Crear, listar, ver y distribución (`/admin/productos/distribucion`) | Nombre, descripción, unidad y estado | Estado reversible; `DELETE` solo sin necesidades vinculadas |
| **Campañas** | Crear, listar y ver (públicas si activas, comedor activo y en fechas) | Comedor, contenido y fechas inicio/fin | Estado reversible; `DELETE` físico |

---

## 2. Desarrollo de roles (No Admin): `DONADOR` y `COMEDOR`

### Rol `DONADOR`
Cualquier usuario puede registrarse como donador y gestionar sus aportes:

1. **Registro e inicio de sesión**:
   - `GET/POST /registro` (`RegistroServlet` -> `web/views/auth/registro.jsp`): valida datos, verifica correo único, cifra contraseña con `PasswordUtil.hash` y registra con rol `DONADOR`.
   - `GET/POST /login` (`LoginServlet` -> `web/views/auth/login.jsp`): autentica cuenta `ACTIVO`, regenera ID de sesión y token `csrf`, y redirige según rol (o al formulario de donación si venía de `retornoDonacion`).
2. **Panel y perfil**:
   - `GET /donante/dashboard` (`DonadorDashboardServlet` -> `web/views/donante/dashboard.jsp`): resumen de aportes vigentes por estado y accesos rápidos.
   - `GET/POST /donante/perfil` (`PerfilServlet` -> `web/views/donante/perfil.jsp`): actualiza nombre, apellido y teléfono vía `UsuarioDAO.actualizarPerfil`.
3. **Realizar donaciones**:
   - `GET/POST /donante/donaciones/nueva` (`DonacionServlet` -> `web/views/donante/realizar-donacion.jsp`): permite elegir modalidad **`DIRECTA`**, **`ACOPIO`** (seleccionando un `PuntoAcopio` activo) o **`RECOJO`** (registrando dirección, provincia, distrito, zona, referencia, fecha futura, horario y teléfono en `SolicitudRecojo`).
   - Soporta donación en lote (hasta el límite `MAX_DONACIONES_LOTE`, máximo 5, si el donador ya tiene al menos 1 donación previa).
4. **Mis donaciones, seguimiento y logística**:
   - `GET /donante/donaciones` (`DonacionServlet` -> `web/views/donante/mis-donaciones.jsp`): historial de aportes propios.
   - `GET/POST /donante/seguimiento` (`EntregaServlet` -> `web/views/entregas/listar.jsp`): seguimiento de eventos e incidencias; permite `accion=cancelar` si la donación está `PENDIENTE` o `ACEPTADA` y aún no entró a custodia física (`EN_ACOPIO` / `EN_TRASLADO`).
   - `GET /donante/logistica/recojos` y `/donante/logistica/historial` (`LogisticaController`): consulta de solicitudes de recojo e historial propio.

### Rol `COMEDOR` (y acceso combinado para `DONADOR` encargado)
Existen dos formas de operar un comedor, unificadas por `Usuario.isEncargadoComedor()` y validadas en `SeguridadFilter`:
- **Cuenta exclusiva `COMEDOR`** ("Encargado del comedor", vinculada mediante `usuarios.comedor_id`).
- **Acceso combinado**: un `DONADOR` asignado como `comedores.responsable_id` accede tanto a `/donante/*` como a `/comedor/*`. En ambos casos, `SeguridadFilter` exige que el comedor asignado esté `ACTIVO`.

Funcionalidades del rol comedor:
1. **Panel del comedor** (`GET /comedor/dashboard` -> `PortalComedorServlet` -> `web/views/comedor/dashboard.jsp`): muestra datos del comedor, conteo de necesidades activas, resumen de entregas e incidencias.
2. **CRUD propio de necesidades** (`GET/POST /comedor/necesidades` -> `PortalComedorServlet` -> `NecesidadDAO.gestionarPropia` -> `web/views/comedor/necesidades.jsp`): permite crear, editar, activar/inactivar (`accion=estado`) o eliminar (`accion=eliminar`) únicamente las necesidades de su propio comedor, seleccionando productos del catálogo o escribiendo uno personalizado.
3. **Gestión de entregas, recepciones e incidencias** (`GET/POST /comedor/donaciones`, `/comedor/recepciones`, `/comedor/incidencias` -> `EntregaServlet` -> `EntregaDAO`):
   - **Evaluar pendientes** (`accion=aceptar` / `rechazar`): pasa la donación de `PENDIENTE` a `ACEPTADA` o `RECHAZADA`.
   - **Confirmar recepción física** (`accion=recibir`): exige `confirmacionFisica=on`, `cantidadRecibida` (`> 0` y `<= cantidad declarada`), `constancia` y `observaciones`. Registra en `recepciones_donacion` con resultado `TOTAL` o `PARCIAL`. *(Control antifraude: un `DONADOR` encargado no puede confirmar la recepción de su propia donación).*
   - **Reportar incidencia** (`accion=incidencia`): abre una incidencia `ABIERTA` en `incidencias_entrega` para revisión del administrador.

---

## 3. Ciclo de vida de procesos completos

### Ciclo completo de una Donación y Entrega

```text
[Necesidad / Campaña activa en Comedor]
        │
        ▼
[1. Registro por DONADOR] ──► Estado: PENDIENTE
        │
        ├──► (Donador cancela antes de custodia) ──► CANCELADA
        ├──► (Comedor rechaza) ─────────────────────► RECHAZADA
        │
        ▼ (Comedor acepta)
   Estado: ACEPTADA
        │
        ├── Modalidad DIRECTA ────────────────────────────────────────┐
        │                                                             │
        ├── Modalidad ACOPIO (Admin en /admin/entregas):              │
        │     accion=ingreso ──► historial: EN_ACOPIO (PROGRAMADA)    │
        │     accion=salida  ──► historial: EN_TRASLADO               │
        │                                                             │
        └── Modalidad RECOJO (Admin en /admin/logistica/recojos       │
              y /admin/logistica/rutas):                              │
              Solicitud: SOLICITADO ─► PROGRAMADO ─► RECOGIDO         │
              Ruta:      PLANIFICADA ─► EN_PROCESO ─► COMPLETADA      │
                                                                      │
                                                                      ▼
[2. Confirmación física del COMEDOR (/comedor/donaciones, accion=recibir)]
        │
        ├── Cantidad recibida == declarada ──► ENTREGADA (resultado: TOTAL)
        └── Cantidad recibida <  declarada ──► ENTREGADA (resultado: PARCIAL)
                                                  └── Crea incidencia ABIERTA automática
                                                         │
                                                         ▼ (Admin en /admin/entregas, accion=resolver)
                                                   Incidencia RESUELTA
```

### Ciclo de vigencia vs. eliminación
- **Vigencia lógica (`ACTIVO`/`ACTIVA` <-> `INACTIVO`/`INACTIVA`)**: oculta el registro de catálogos públicos y nuevas operaciones, manteniendo intacto su historial en MySQL.
- **Eliminación física (`DELETE`)**: borra la fila definitivamente solo cuando no existen referencias en tablas hijas (`necesidades`, `donaciones`, `campanias`, `recepciones_donacion`, etc.).

---

## 4. Desarrollo de rol `ADMIN`: Usuarios CRUD y Configuración

El acceso a `/admin/*` está restringido por `SeguridadFilter` a usuarios con rol `ADMIN` y estado `ACTIVO`.

### Usuarios CRUD (`/admin/usuarios`)
Gestionado por `AdminUsuarioServlet`, `UsuarioDAO` y `LogisticaService`, con vistas en `web/views/admin/usuarios/{listar,formulario,detalle}.jsp`:
- **Crear / Editar (`accion=guardar`)**: permite gestionar cuentas con rol `DONADOR`, `DONADOR_ENCARGADO` (donador asignado como responsable de un comedor) o `COMEDOR` (encargado exclusivo). Valida correo único, teléfono, comedor disponible y hash de contraseña al crear.
- **Protección de cuentas `ADMIN`**: `AdminUsuarioServlet` devuelve `403` si se intenta abrir el formulario de edición de un `ADMIN`, y `UsuarioDAO.eliminar` impide borrar administradores.
- **Cambio de estado (`accion=estado`)**: activa o inactiva la cuenta registrando un motivo obligatorio en el historial administrativo (`LogisticaService.cuenta`).
- **Eliminación (`accion=eliminar`)**: ejecuta `UsuarioDAO.eliminar(id)`, bloqueando el borrado si el usuario es `ADMIN` o tiene donaciones asociadas.

### Configuración del sistema (`/admin/configuracion`)
Gestionado por `ConfiguracionServlet`, `ConfiguracionDAO` y `web/views/admin/configuracion.jsp`:
- Permite leer y actualizar en la tabla `configuracion` dos límites operativos:
  - `MAX_DONACIONES_ACTIVAS`: entre `1` y `100`.
  - `MAX_DONACIONES_LOTE`: entre `1` y `5` (y nunca mayor a `MAX_DONACIONES_ACTIVAS`).
- `ConfiguracionDAO.guardar` valida que el actor sea un `ADMIN` activo dentro de una transacción (`FOR UPDATE`) y aplica los cambios únicamente a nuevas operaciones.

### Otros módulos administrativos
- **Dashboard** (`/admin/dashboard` -> `AdminDashboardServlet`): indicadores reales de comedores, donadores, donaciones vigentes y accesos rápidos.
- **Comedores, Necesidades, Productos, Campañas y Donaciones**: sus respectivos `Admin*Servlet` bajo `/admin/*`.
- **Entregas e Incidencias** (`/admin/entregas` -> `EntregaServlet`): registro de `ingreso`/`salida` en acopio y resolución (`resolver`) de incidencias abiertas.
- **Logística T3** (`/admin/logistica/*` -> `LogisticaController`): dashboard logístico, CRUD de puntos de acopio (`/puntos`), coordinación de recojos (`/recojos`), planificación de rutas y paradas (`/rutas`), historial/comportamiento de usuarios (`/historial`, `/cuenta`), cierre administrativo de donaciones (`/cerrar-donacion`) y alertas (`/alertas`).

---

## 5. Uso de Maven, MVC, JDBC y DAO en el proyecto

### Maven (`pom.xml`)
- **Compilación y empaquetado**: `packaging=war`, Java `21` (`<maven.compiler.release>21</maven.compiler.release>`), código fuente en `src/java`, recursos en `src/resources` y contenido web en `web/`.
- **Dependencias principales**:
  - `org.springframework:spring-webmvc:6.2.19` (módulo de logística).
  - `jakarta.servlet:jakarta.servlet-api:6.0.0` (`provided`, provisto por Tomcat 10.1).
  - `jakarta.servlet.jsp.jstl:jakarta.servlet.jsp.jstl-api:3.0.2` y `org.glassfish.web:jakarta.servlet.jsp.jstl:3.0.1`.
  - `com.mysql:mysql-connector-j:8.4.0`.
- **Comandos habituales**:
  - Compilar WAR local: `mvn clean package` -> genera `target/ComedorSolidario.war`.
  - Compilar WAR para compartir sin credenciales locales: `mvn clean package -Pcompartir` (perfil `compartir` excluye `WEB-INF/classes/db.properties`).

### Arquitectura MVC (doble mecanismo de controladores)
1. **Modelo (`src/java/com/comedorsolidario/model/`)**: JavaBeans encapsulados sin SQL (`Usuario`, `Comedor`, `Necesidad`, `Donacion`, `Producto`, `Campania`, `PuntoAcopio`, `SolicitudRecojo`, `RutaRecojo`, `DetalleRutaRecojo`, `ResumenProducto`).
2. **Vista (`web/views/` y `web/WEB-INF/tags/`)**: páginas JSP con JSTL y etiquetas reutilizables (`fotoComedor.tag`, `icono.tag`, `crearPassword.tag`). El acceso directo desde navegador a `/views/*` está bloqueado con `404` por `SeguridadFilter`; solo se accede mediante `forward` interno.
3. **Controlador**:
   - **Servlets Jakarta** (`src/java/com/comedorsolidario/controller/*.java`, extendiendo `BaseServlet`): manejan las rutas públicas, autenticación, `/donante/*`, `/comedor/*` y `/admin/*`.
   - **Spring WebMVC** (`LogisticaConfig` + `LogisticaController` declarado como `DispatcherServlet` en `web/WEB-INF/web.xml`): maneja `/admin/logistica/*`, `/donante/logistica/*` y `/acopio/*`, resolviendo vistas en `/views/logistica/*.jsp`.
   - **Capa de servicio (`src/java/com/comedorsolidario/service/`)**: `CatalogoNecesidadesService`, `ResumenProductosService`, `ResumenEntregasService` y `LogisticaService` encapsulan reglas de negocio y agregaciones antes de pasar datos a la vista.

### JDBC (`ConexionBD` y `JdbcDAO`)
- **`src/java/com/comedorsolidario/util/ConexionBD.java`**: carga el driver `com.mysql.cj.jdbc.Driver` y obtiene conexiones mediante `DriverManager.getConnection(...)`. Lee primero variables de entorno (`CS_DB_URL`, `CS_DB_USER`, `CS_DB_PASSWORD`) y, en su defecto, `src/resources/db.properties` (`db.url`, `db.user`, `db.password`).
- **`src/java/com/comedorsolidario/dao/JdbcDAO.java`**:
  - Usa `PreparedStatement` parametrizado (`?`) en todos los métodos (`consultar`, `ejecutar`, `insertar`, `contar`, `eliminarRegistro`).
  - Cierra `Connection`, `PreparedStatement` y `ResultSet` automáticamente con `try-with-resources`.
  - Recupera IDs autogenerados con `Statement.RETURN_GENERATED_KEYS`.
  - Centraliza transacciones atómicas en `JdbcDAO.transaccion(...)` (`setAutoCommit(false)`, `commit()`, `rollback()`).

### DAO (`src/java/com/comedorsolidario/dao/`)
Cada entidad y módulo tiene su DAO dedicado (`UsuarioDAO`, `ComedorDAO`, `NecesidadDAO`, `DonacionDAO`, `ProductoDAO`, `CampaniaDAO`, `EntregaDAO`, `ConfiguracionDAO`, `PuntoAcopioDAO`, `SolicitudRecojoDAO`, `RutaRecojoDAO`, `DetalleRutaRecojoDAO`, `LogisticaDAO`), invocando a `JdbcDAO` desde los Servlets y Services.

---

## 6. Mapa de rutas del proyecto

| Ámbito | Ruta URL | Controlador | DAO / Service principal | Vista JSP |
| --- | --- | --- | --- | --- |
| **Público** | `/inicio` | `InicioServlet` | `ComedorDAO`, `UsuarioDAO`, `DonacionDAO` | `web/index.jsp` |
| **Público** | `/comedores`, `/comedores/detalle` | `ComedorServlet` | `ComedorDAO`, `NecesidadDAO`, `CampaniaDAO` | `public/comedores.jsp`, `public/detalle-comedor.jsp` |
| **Público** | `/foto-comedor` | `FotoComedorServlet` | `ComedorDAO`, `ImagenComedor` | Imagen binaria (`PNG`/`JPG`/`SVG`) |
| **Público** | `/acopio/puntos` | `LogisticaController` (Spring MVC) | `PuntoAcopioDAO` | `logistica/puntos.jsp` |
| **Auth** | `/login`, `/registro`, `/logout` | `LoginServlet`, `RegistroServlet`, `LogoutServlet` | `UsuarioDAO`, `PasswordUtil` | `auth/login.jsp`, `auth/registro.jsp` |
| **Donador** | `/donante/dashboard` | `DonadorDashboardServlet` | `DonacionDAO` | `donante/dashboard.jsp` |
| **Donador** | `/donante/perfil` | `PerfilServlet` | `UsuarioDAO` | `donante/perfil.jsp` |
| **Donador** | `/donante/donaciones`, `/donante/donaciones/nueva` | `DonacionServlet` | `DonacionDAO`, `ComedorDAO`, `ProductoDAO`, `PuntoAcopioDAO`, `ConfiguracionDAO` | `donante/mis-donaciones.jsp`, `donante/realizar-donacion.jsp` |
| **Donador** | `/donante/seguimiento` | `EntregaServlet` | `EntregaDAO`, `ResumenEntregasService` | `entregas/listar.jsp` |
| **Donador** | `/donante/logistica/recojos`, `/donante/logistica/historial` | `LogisticaController` (Spring MVC) | `SolicitudRecojoDAO`, `DonacionDAO`, `LogisticaService` | `logistica/recojos.jsp`, `logistica/historial.jsp` |
| **Comedor** | `/comedor/dashboard`, `/comedor/necesidades` | `PortalComedorServlet` | `ComedorDAO`, `NecesidadDAO`, `EntregaDAO`, `CatalogoNecesidadesService` | `comedor/dashboard.jsp`, `comedor/necesidades.jsp` |
| **Comedor** | `/comedor/donaciones`, `/comedor/recepciones`, `/comedor/incidencias` | `EntregaServlet` | `EntregaDAO`, `ResumenEntregasService` | `entregas/listar.jsp` |
| **Admin** | `/admin/dashboard` | `AdminDashboardServlet` | `ComedorDAO`, `UsuarioDAO`, `DonacionDAO` | `admin/dashboard.jsp` |
| **Admin** | `/admin/comedores`, `/formulario`, `/detalle` | `AdminComedorServlet` | `ComedorDAO`, `UsuarioDAO`, `ImagenComedor`, `UbicacionComedor` | `admin/comedores/*.jsp` |
| **Admin** | `/admin/necesidades`, `/formulario`, `/detalle` (y `#catalogo`) | `NecesidadServlet` | `NecesidadDAO`, `ComedorDAO`, `ProductoDAO`, `ResumenProductosService` | `admin/necesidades/*.jsp` (vista única de necesidades y productos) |
| **Admin** | `/admin/usuarios`, `/formulario`, `/detalle` | `AdminUsuarioServlet` | `UsuarioDAO`, `ComedorDAO`, `LogisticaService` | `admin/usuarios/*.jsp` |
| **Admin** | `/admin/donaciones`, `/formulario`, `/detalle` | `AdminDonacionServlet` | `DonacionDAO`, `ComedorDAO`, `UsuarioDAO` | `admin/donaciones/*.jsp` |
| **Admin** | `/admin/productos` (redirige a `/admin/necesidades#catalogo`), `/formulario`, `/detalle`, `/distribucion` | `AdminProductoServlet` | `ProductoDAO`, `NecesidadDAO`, `ResumenProductosService` | `admin/necesidades/listar.jsp`, `admin/productos/{formulario,detalle,distribucion}.jsp` |
| **Admin** | `/admin/campanias`, `/formulario`, `/detalle` | `AdminCampaniaServlet` | `CampaniaDAO`, `ComedorDAO` | `admin/campanias/*.jsp` |
| **Admin** | `/admin/entregas` | `EntregaServlet` | `EntregaDAO`, `ResumenEntregasService` | `entregas/listar.jsp` |
| **Admin** | `/admin/configuracion` | `ConfiguracionServlet` | `ConfiguracionDAO` | `admin/configuracion.jsp` |
| **Admin** | `/admin/logistica/{dashboard,puntos,recojos,rutas,historial,cuenta,cerrar-donacion,alertas}` | `LogisticaController` (Spring MVC) | `LogisticaService`, `PuntoAcopioDAO`, `SolicitudRecojoDAO`, `RutaRecojoDAO`, `DetalleRutaRecojoDAO` | `logistica/*.jsp` |
