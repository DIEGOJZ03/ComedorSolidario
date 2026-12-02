# Inventario de clases y operaciones reales

55 clases principales y 2 interfaces internas: 57 tipos del proyecto. Análisis sintáctico y semántico con javac --release 21; no se ejecutaron clases ni se accedió a MySQL.

## com.comedorsolidario.config.LogisticaConfig

Fuente: `C:/Users/diego/OneDrive/Documentos/Soluciones Web/ComedorSolidario/ComedorSolidario-yoel/src/java/com/comedorsolidario/config/LogisticaConfig.java`.

Modificadores: `[public]`. Padre: `java.lang.Object`.

Anotaciones: `@Configuration`, `@EnableWebMvc`, `@ComponentScan(value = {"com.comedorsolidario.controller.logistica", "com.comedorsolidario.service.logistica"})`.

### Atributos declarados


### Constructores y métodos declarados

- `[public] LogisticaConfig()`.
- `[public] vistas() : InternalResourceViewResolver`.

Dependencias Java: .

## com.comedorsolidario.controller.AdminCampaniaServlet

Fuente: `C:/Users/diego/OneDrive/Documentos/Soluciones Web/ComedorSolidario/ComedorSolidario-yoel/src/java/com/comedorsolidario/controller/AdminCampaniaServlet.java`.

Modificadores: `[public]`. Padre: `com.comedorsolidario.controller.BaseServlet`.

Anotaciones: `@WebServlet(value = {"/admin/campanias", "/admin/campanias/formulario", "/admin/campanias/detalle"})`.

### Atributos declarados


### Constructores y métodos declarados

- `[public] AdminCampaniaServlet()`.
- `[protected] get(r : HttpServletRequest, s : HttpServletResponse) : void`.
- `[private] formulario(r : HttpServletRequest, s : HttpServletResponse) : void`.
- `[protected] post(r : HttpServletRequest, s : HttpServletResponse) : void`.

Dependencias Java: `com.comedorsolidario.controller.BaseServlet`, `com.comedorsolidario.dao.CampaniaDAO`, `com.comedorsolidario.dao.ComedorDAO`, `com.comedorsolidario.model.Campania`.

## com.comedorsolidario.controller.AdminComedorServlet

Fuente: `C:/Users/diego/OneDrive/Documentos/Soluciones Web/ComedorSolidario/ComedorSolidario-yoel/src/java/com/comedorsolidario/controller/AdminComedorServlet.java`.

Modificadores: `[public]`. Padre: `com.comedorsolidario.controller.BaseServlet`.

Anotaciones: `@WebServlet(value = {"/admin/comedores", "/admin/comedores/formulario", "/admin/comedores/detalle"})`, `@MultipartConfig(fileSizeThreshold = 1024 * 1024, maxFileSize = 5 * 1024 * 1024, maxRequestSize = 6 * 1024 * 1024)`.

### Atributos declarados


### Constructores y métodos declarados

- `[public] AdminComedorServlet()`.
- `[protected] get(r : HttpServletRequest, s : HttpServletResponse) : void`.
- `[protected] post(r : HttpServletRequest, s : HttpServletResponse) : void`.
- `[private] cargarOpciones(r : HttpServletRequest, c : Comedor) : void`.

Dependencias Java: `com.comedorsolidario.controller.BaseServlet`, `com.comedorsolidario.dao.ComedorDAO`, `com.comedorsolidario.dao.NecesidadDAO`, `com.comedorsolidario.model.Comedor`, `com.comedorsolidario.util.ImagenComedor`, `com.comedorsolidario.util.UbicacionComedor`.

## com.comedorsolidario.controller.AdminDashboardServlet

Fuente: `C:/Users/diego/OneDrive/Documentos/Soluciones Web/ComedorSolidario/ComedorSolidario-yoel/src/java/com/comedorsolidario/controller/AdminDashboardServlet.java`.

Modificadores: `[public]`. Padre: `com.comedorsolidario.controller.BaseServlet`.

Anotaciones: `@WebServlet(value = {"/admin/dashboard"})`.

### Atributos declarados


### Constructores y métodos declarados

- `[public] AdminDashboardServlet()`.
- `[protected] get(r : HttpServletRequest, s : HttpServletResponse) : void`.

Dependencias Java: `com.comedorsolidario.controller.BaseServlet`, `com.comedorsolidario.dao.ComedorDAO`, `com.comedorsolidario.dao.DonacionDAO`, `com.comedorsolidario.dao.UsuarioDAO`, `com.comedorsolidario.service.logistica.LogisticaService`.

## com.comedorsolidario.controller.AdminDonacionServlet

Fuente: `C:/Users/diego/OneDrive/Documentos/Soluciones Web/ComedorSolidario/ComedorSolidario-yoel/src/java/com/comedorsolidario/controller/AdminDonacionServlet.java`.

Modificadores: `[public]`. Padre: `com.comedorsolidario.controller.BaseServlet`.

Anotaciones: `@WebServlet(value = {"/admin/donaciones", "/admin/donaciones/detalle", "/admin/donaciones/formulario"})`.

### Atributos declarados


### Constructores y métodos declarados

- `[public] AdminDonacionServlet()`.
- `[protected] get(r : HttpServletRequest, s : HttpServletResponse) : void`.
- `[private] formulario(r : HttpServletRequest, s : HttpServletResponse) : void`.
- `[protected] post(r : HttpServletRequest, s : HttpServletResponse) : void`.

Dependencias Java: `com.comedorsolidario.controller.BaseServlet`, `com.comedorsolidario.dao.ComedorDAO`, `com.comedorsolidario.dao.DonacionDAO`, `com.comedorsolidario.dao.EntregaDAO`, `com.comedorsolidario.dao.UsuarioDAO`, `com.comedorsolidario.model.Donacion`, `com.comedorsolidario.model.Usuario`.

## com.comedorsolidario.controller.AdminProductoServlet

Fuente: `C:/Users/diego/OneDrive/Documentos/Soluciones Web/ComedorSolidario/ComedorSolidario-yoel/src/java/com/comedorsolidario/controller/AdminProductoServlet.java`.

Modificadores: `[public]`. Padre: `com.comedorsolidario.controller.BaseServlet`.

Anotaciones: `@WebServlet(value = {"/admin/productos", "/admin/productos/formulario", "/admin/productos/detalle", "/admin/productos/distribucion"})`.

### Atributos declarados


### Constructores y métodos declarados

- `[public] AdminProductoServlet()`.
- `[protected] get(r : HttpServletRequest, s : HttpServletResponse) : void`.
- `[private] formulario(r : HttpServletRequest, s : HttpServletResponse) : void`.
- `[protected] post(r : HttpServletRequest, s : HttpServletResponse) : void`.

Dependencias Java: `com.comedorsolidario.controller.BaseServlet`, `com.comedorsolidario.dao.NecesidadDAO`, `com.comedorsolidario.dao.ProductoDAO`, `com.comedorsolidario.model.Necesidad`, `com.comedorsolidario.model.Producto`, `com.comedorsolidario.model.ResumenProducto`, `com.comedorsolidario.service.ResumenProductosService`.

## com.comedorsolidario.controller.AdminUsuarioServlet

Fuente: `C:/Users/diego/OneDrive/Documentos/Soluciones Web/ComedorSolidario/ComedorSolidario-yoel/src/java/com/comedorsolidario/controller/AdminUsuarioServlet.java`.

Modificadores: `[public]`. Padre: `com.comedorsolidario.controller.BaseServlet`.

Anotaciones: `@WebServlet(value = {"/admin/usuarios", "/admin/usuarios/formulario", "/admin/usuarios/detalle"})`.

### Atributos declarados


### Constructores y métodos declarados

- `[public] AdminUsuarioServlet()`.
- `[protected] get(r : HttpServletRequest, s : HttpServletResponse) : void`.
- `[protected] post(r : HttpServletRequest, s : HttpServletResponse) : void`.

Dependencias Java: `com.comedorsolidario.controller.BaseServlet`, `com.comedorsolidario.dao.ComedorDAO`, `com.comedorsolidario.dao.UsuarioDAO`, `com.comedorsolidario.model.Usuario`, `com.comedorsolidario.service.logistica.LogisticaService`, `com.comedorsolidario.util.PasswordUtil`.

## com.comedorsolidario.controller.BaseServlet

Fuente: `C:/Users/diego/OneDrive/Documentos/Soluciones Web/ComedorSolidario/ComedorSolidario-yoel/src/java/com/comedorsolidario/controller/BaseServlet.java`.

Modificadores: `[public, abstract]`. Padre: `jakarta.servlet.http.HttpServlet`.

### Atributos declarados


### Constructores y métodos declarados

- `[public] BaseServlet()`.
- `[protected, final] doGet(r : HttpServletRequest, s : HttpServletResponse) : void`.
- `[protected, final] doPost(r : HttpServletRequest, s : HttpServletResponse) : void`.
- `[private] ejecutar(r : HttpServletRequest, s : HttpServletResponse, post : boolean) : void`.
- `[protected] get(r : HttpServletRequest, s : HttpServletResponse) : void`.
- `[protected] post(r : HttpServletRequest, s : HttpServletResponse) : void`.
- `[protected] vista(r : HttpServletRequest, s : HttpServletResponse, ruta : String) : void`.
- `[protected] ir(r : HttpServletRequest, s : HttpServletResponse, ruta : String, mensaje : String) : void`.
- `[protected] usuarioId(r : HttpServletRequest) : int`.

Dependencias Java: .

## com.comedorsolidario.controller.ComedorServlet

Fuente: `C:/Users/diego/OneDrive/Documentos/Soluciones Web/ComedorSolidario/ComedorSolidario-yoel/src/java/com/comedorsolidario/controller/ComedorServlet.java`.

Modificadores: `[public]`. Padre: `com.comedorsolidario.controller.BaseServlet`.

Anotaciones: `@WebServlet(value = {"/comedores", "/comedores/detalle"})`.

### Atributos declarados


### Constructores y métodos declarados

- `[public] ComedorServlet()`.
- `[protected] get(r : HttpServletRequest, s : HttpServletResponse) : void`.

Dependencias Java: `com.comedorsolidario.controller.BaseServlet`, `com.comedorsolidario.dao.CampaniaDAO`, `com.comedorsolidario.dao.ComedorDAO`, `com.comedorsolidario.dao.NecesidadDAO`, `com.comedorsolidario.model.Comedor`, `com.comedorsolidario.util.UbicacionComedor`.

## com.comedorsolidario.controller.ConfiguracionServlet

Fuente: `C:/Users/diego/OneDrive/Documentos/Soluciones Web/ComedorSolidario/ComedorSolidario-yoel/src/java/com/comedorsolidario/controller/ConfiguracionServlet.java`.

Modificadores: `[public]`. Padre: `com.comedorsolidario.controller.BaseServlet`.

Anotaciones: `@WebServlet(value = "/admin/configuracion")`.

### Atributos declarados


### Constructores y métodos declarados

- `[public] ConfiguracionServlet()`.
- `[protected] get(r : HttpServletRequest, s : HttpServletResponse) : void`.
- `[protected] post(r : HttpServletRequest, s : HttpServletResponse) : void`.

Dependencias Java: `com.comedorsolidario.controller.BaseServlet`, `com.comedorsolidario.dao.ConfiguracionDAO`.

## com.comedorsolidario.controller.DonacionServlet

Fuente: `C:/Users/diego/OneDrive/Documentos/Soluciones Web/ComedorSolidario/ComedorSolidario-yoel/src/java/com/comedorsolidario/controller/DonacionServlet.java`.

Modificadores: `[public]`. Padre: `com.comedorsolidario.controller.BaseServlet`.

Anotaciones: `@WebServlet(value = {"/donante/donaciones", "/donante/donaciones/nueva"})`.

### Atributos declarados


### Constructores y métodos declarados

- `[public] DonacionServlet()`.
- `[protected] get(r : HttpServletRequest, s : HttpServletResponse) : void`.
- `[private] formulario(r : HttpServletRequest, s : HttpServletResponse) : void`.
- `[protected] post(r : HttpServletRequest, s : HttpServletResponse) : void`.

Dependencias Java: `com.comedorsolidario.controller.BaseServlet`, `com.comedorsolidario.dao.ComedorDAO`, `com.comedorsolidario.dao.ConfiguracionDAO`, `com.comedorsolidario.dao.DonacionDAO`, `com.comedorsolidario.dao.JdbcDAO`, `com.comedorsolidario.dao.ProductoDAO`, `com.comedorsolidario.dao.PuntoAcopioDAO`, `com.comedorsolidario.dao.UsuarioDAO`, `com.comedorsolidario.model.Donacion`, `com.comedorsolidario.model.Producto`, `com.comedorsolidario.model.SolicitudRecojo`, `com.comedorsolidario.service.logistica.LogisticaService`.

## com.comedorsolidario.controller.DonadorDashboardServlet

Fuente: `C:/Users/diego/OneDrive/Documentos/Soluciones Web/ComedorSolidario/ComedorSolidario-yoel/src/java/com/comedorsolidario/controller/DonadorDashboardServlet.java`.

Modificadores: `[public]`. Padre: `com.comedorsolidario.controller.BaseServlet`.

Anotaciones: `@WebServlet(value = {"/donante/dashboard"})`.

### Atributos declarados


### Constructores y métodos declarados

- `[public] DonadorDashboardServlet()`.
- `[protected] get(r : HttpServletRequest, s : HttpServletResponse) : void`.

Dependencias Java: `com.comedorsolidario.controller.BaseServlet`, `com.comedorsolidario.dao.DonacionDAO`.

## com.comedorsolidario.controller.EntregaServlet

Fuente: `C:/Users/diego/OneDrive/Documentos/Soluciones Web/ComedorSolidario/ComedorSolidario-yoel/src/java/com/comedorsolidario/controller/EntregaServlet.java`.

Modificadores: `[public]`. Padre: `com.comedorsolidario.controller.BaseServlet`.

Anotaciones: `@WebServlet(value = {"/admin/entregas", "/comedor/donaciones", "/donante/seguimiento"})`.

### Atributos declarados


### Constructores y métodos declarados

- `[public] EntregaServlet()`.
- `[protected] get(r : HttpServletRequest, s : HttpServletResponse) : void`.
- `[protected] post(r : HttpServletRequest, s : HttpServletResponse) : void`.

Dependencias Java: `com.comedorsolidario.controller.BaseServlet`, `com.comedorsolidario.dao.EntregaDAO`.

## com.comedorsolidario.controller.FotoComedorServlet

Fuente: `C:/Users/diego/OneDrive/Documentos/Soluciones Web/ComedorSolidario/ComedorSolidario-yoel/src/java/com/comedorsolidario/controller/FotoComedorServlet.java`.

Modificadores: `[public]`. Padre: `com.comedorsolidario.controller.BaseServlet`.

Anotaciones: `@WebServlet(value = "/foto-comedor")`.

### Atributos declarados


### Constructores y métodos declarados

- `[public] FotoComedorServlet()`.
- `[protected] get(r : HttpServletRequest, s : HttpServletResponse) : void`.

Dependencias Java: `com.comedorsolidario.controller.BaseServlet`, `com.comedorsolidario.dao.ComedorDAO`, `com.comedorsolidario.model.Comedor`, `com.comedorsolidario.util.ImagenComedor`.

## com.comedorsolidario.controller.InicioServlet

Fuente: `C:/Users/diego/OneDrive/Documentos/Soluciones Web/ComedorSolidario/ComedorSolidario-yoel/src/java/com/comedorsolidario/controller/InicioServlet.java`.

Modificadores: `[public]`. Padre: `com.comedorsolidario.controller.BaseServlet`.

Anotaciones: `@WebServlet(value = {"/inicio"})`.

### Atributos declarados


### Constructores y métodos declarados

- `[public] InicioServlet()`.
- `[protected] get(r : HttpServletRequest, s : HttpServletResponse) : void`.

Dependencias Java: `com.comedorsolidario.controller.BaseServlet`, `com.comedorsolidario.dao.ComedorDAO`, `com.comedorsolidario.dao.DonacionDAO`, `com.comedorsolidario.dao.UsuarioDAO`.

## com.comedorsolidario.controller.LoginServlet

Fuente: `C:/Users/diego/OneDrive/Documentos/Soluciones Web/ComedorSolidario/ComedorSolidario-yoel/src/java/com/comedorsolidario/controller/LoginServlet.java`.

Modificadores: `[public]`. Padre: `com.comedorsolidario.controller.BaseServlet`.

Anotaciones: `@WebServlet(value = {"/login"})`.

### Atributos declarados


### Constructores y métodos declarados

- `[public] LoginServlet()`.
- `[protected] get(r : HttpServletRequest, s : HttpServletResponse) : void`.
- `[protected] post(r : HttpServletRequest, s : HttpServletResponse) : void`.
- `[private] destino(r : HttpServletRequest, s : HttpServletResponse) : void`.

Dependencias Java: `com.comedorsolidario.controller.BaseServlet`, `com.comedorsolidario.dao.UsuarioDAO`, `com.comedorsolidario.model.Usuario`, `com.comedorsolidario.util.PasswordUtil`.

## com.comedorsolidario.controller.logistica.LogisticaController

Fuente: `C:/Users/diego/OneDrive/Documentos/Soluciones Web/ComedorSolidario/ComedorSolidario-yoel/src/java/com/comedorsolidario/controller/logistica/LogisticaController.java`.

Modificadores: `[public]`. Padre: `java.lang.Object`.

Anotaciones: `@Controller`.

### Atributos declarados

- `[private, final] LogisticaService service`.

### Constructores y métodos declarados

- `[public] LogisticaController(service : LogisticaService)`.
- `[private] admin(r : HttpServletRequest) : boolean`.
- `[private] exigirAdmin(r : HttpServletRequest) : void`.
- `[private] usuario(r : HttpServletRequest) : int`.
- `[private] ok(r : HttpServletRequest, path : String, mensaje : String) : String`.
- `[public] puntos(r : HttpServletRequest, m : Model) : String`.
- `[public] guardarPunto(r : HttpServletRequest) : String`.
- `[public] recojos(r : HttpServletRequest, m : Model) : String`.
- `[public] coordinar(r : HttpServletRequest) : String`.
- `[public] rutas(r : HttpServletRequest, m : Model) : String`.
- `[public] ruta(r : HttpServletRequest) : String`.
- `[public] historial(r : HttpServletRequest, m : Model) : String`.
- `[public] cuenta(r : HttpServletRequest) : String`.
- `[public] cerrar(r : HttpServletRequest) : String`.
- `[public] alertas(r : HttpServletRequest, m : Model) : String`.
- `[public] validacion(e : IllegalArgumentException, s : HttpServletResponse, m : Model) : String`.
- `[public] persistencia(e : SQLException, r : HttpServletRequest, s : HttpServletResponse, m : Model) : String`.

Dependencias Java: `com.comedorsolidario.dao.DetalleRutaRecojoDAO`, `com.comedorsolidario.dao.DonacionDAO`, `com.comedorsolidario.dao.PuntoAcopioDAO`, `com.comedorsolidario.dao.RutaRecojoDAO`, `com.comedorsolidario.dao.SolicitudRecojoDAO`, `com.comedorsolidario.dao.UsuarioDAO`, `com.comedorsolidario.model.PuntoAcopio`, `com.comedorsolidario.model.RutaRecojo`, `com.comedorsolidario.service.logistica.LogisticaService`.

## com.comedorsolidario.controller.LogoutServlet

Fuente: `C:/Users/diego/OneDrive/Documentos/Soluciones Web/ComedorSolidario/ComedorSolidario-yoel/src/java/com/comedorsolidario/controller/LogoutServlet.java`.

Modificadores: `[public]`. Padre: `com.comedorsolidario.controller.BaseServlet`.

Anotaciones: `@WebServlet(value = {"/logout"})`.

### Atributos declarados


### Constructores y métodos declarados

- `[public] LogoutServlet()`.
- `[protected] post(r : HttpServletRequest, s : HttpServletResponse) : void`.

Dependencias Java: `com.comedorsolidario.controller.BaseServlet`.

## com.comedorsolidario.controller.NecesidadServlet

Fuente: `C:/Users/diego/OneDrive/Documentos/Soluciones Web/ComedorSolidario/ComedorSolidario-yoel/src/java/com/comedorsolidario/controller/NecesidadServlet.java`.

Modificadores: `[public]`. Padre: `com.comedorsolidario.controller.BaseServlet`.

Anotaciones: `@WebServlet(value = {"/admin/necesidades", "/admin/necesidades/formulario", "/admin/necesidades/detalle"})`.

### Atributos declarados


### Constructores y métodos declarados

- `[public] NecesidadServlet()`.
- `[protected] get(r : HttpServletRequest, s : HttpServletResponse) : void`.
- `[private] formulario(r : HttpServletRequest, s : HttpServletResponse) : void`.
- `[protected] post(r : HttpServletRequest, s : HttpServletResponse) : void`.

Dependencias Java: `com.comedorsolidario.controller.BaseServlet`, `com.comedorsolidario.dao.ComedorDAO`, `com.comedorsolidario.dao.NecesidadDAO`, `com.comedorsolidario.dao.ProductoDAO`, `com.comedorsolidario.model.Necesidad`, `com.comedorsolidario.model.Producto`.

## com.comedorsolidario.controller.PerfilServlet

Fuente: `C:/Users/diego/OneDrive/Documentos/Soluciones Web/ComedorSolidario/ComedorSolidario-yoel/src/java/com/comedorsolidario/controller/PerfilServlet.java`.

Modificadores: `[public]`. Padre: `com.comedorsolidario.controller.BaseServlet`.

Anotaciones: `@WebServlet(value = {"/donante/perfil"})`.

### Atributos declarados


### Constructores y métodos declarados

- `[public] PerfilServlet()`.
- `[protected] get(r : HttpServletRequest, s : HttpServletResponse) : void`.
- `[protected] post(r : HttpServletRequest, s : HttpServletResponse) : void`.

Dependencias Java: `com.comedorsolidario.controller.BaseServlet`, `com.comedorsolidario.dao.UsuarioDAO`, `com.comedorsolidario.model.Usuario`.

## com.comedorsolidario.controller.PortalComedorServlet

Fuente: `C:/Users/diego/OneDrive/Documentos/Soluciones Web/ComedorSolidario/ComedorSolidario-yoel/src/java/com/comedorsolidario/controller/PortalComedorServlet.java`.

Modificadores: `[public]`. Padre: `com.comedorsolidario.controller.BaseServlet`.

Anotaciones: `@WebServlet(value = {"/comedor/dashboard", "/comedor/necesidades"})`.

### Atributos declarados


### Constructores y métodos declarados

- `[public] PortalComedorServlet()`.
- `[protected] get(r : HttpServletRequest, s : HttpServletResponse) : void`.
- `[protected] post(r : HttpServletRequest, s : HttpServletResponse) : void`.

Dependencias Java: `com.comedorsolidario.controller.BaseServlet`, `com.comedorsolidario.dao.ComedorDAO`, `com.comedorsolidario.dao.EntregaDAO`, `com.comedorsolidario.dao.NecesidadDAO`, `com.comedorsolidario.model.Necesidad`.

## com.comedorsolidario.controller.RegistroServlet

Fuente: `C:/Users/diego/OneDrive/Documentos/Soluciones Web/ComedorSolidario/ComedorSolidario-yoel/src/java/com/comedorsolidario/controller/RegistroServlet.java`.

Modificadores: `[public]`. Padre: `com.comedorsolidario.controller.BaseServlet`.

Anotaciones: `@WebServlet(value = {"/registro"})`.

### Atributos declarados


### Constructores y métodos declarados

- `[public] RegistroServlet()`.
- `[protected] get(r : HttpServletRequest, s : HttpServletResponse) : void`.
- `[protected] post(r : HttpServletRequest, s : HttpServletResponse) : void`.

Dependencias Java: `com.comedorsolidario.controller.BaseServlet`, `com.comedorsolidario.dao.UsuarioDAO`, `com.comedorsolidario.model.Usuario`, `com.comedorsolidario.util.PasswordUtil`.

## com.comedorsolidario.dao.CampaniaDAO

Fuente: `C:/Users/diego/OneDrive/Documentos/Soluciones Web/ComedorSolidario/ComedorSolidario-yoel/src/java/com/comedorsolidario/dao/CampaniaDAO.java`.

Modificadores: `[public]`. Padre: `com.comedorsolidario.dao.JdbcDAO`.

### Atributos declarados


### Constructores y métodos declarados

- `[public] CampaniaDAO()`.
- `[public] eliminar(id : int) : void`.
- `[public] listar() : List<Campania>`.
- `[public] buscar(id : int) : Campania`.
- `[public] guardar(o : Campania) : void`.
- `[public] cambiarEstado(id : int, estado : String) : void`.
- `[public] listarPublicas(comedorId : int) : List<Campania>`.
- `[private] map(rs : ResultSet) : Campania`.

Dependencias Java: `com.comedorsolidario.dao.JdbcDAO`, `com.comedorsolidario.model.Campania`.

## com.comedorsolidario.dao.ComedorDAO

Fuente: `C:/Users/diego/OneDrive/Documentos/Soluciones Web/ComedorSolidario/ComedorSolidario-yoel/src/java/com/comedorsolidario/dao/ComedorDAO.java`.

Modificadores: `[public]`. Padre: `com.comedorsolidario.dao.JdbcDAO`.

### Atributos declarados


### Constructores y métodos declarados

- `[public] ComedorDAO()`.
- `[public] listarResponsables() : List<String>`.
- `[public] eliminar(id : int) : void`.
- `[public] listar(soloActivos : boolean, zona : String, distrito : String, provincia : String) : List<Comedor>`.
- `[public] buscar(id : int) : Comedor`.
- `[public] guardar(c : Comedor) : void`.
- `[public] cambiarEstado(id : int, estado : String) : void`.
- `[public] total(activos : boolean) : long`.
- `[private] map(rs : ResultSet) : Comedor`.

Dependencias Java: `com.comedorsolidario.dao.JdbcDAO`, `com.comedorsolidario.model.Comedor`.

## com.comedorsolidario.dao.ConfiguracionDAO

Fuente: `C:/Users/diego/OneDrive/Documentos/Soluciones Web/ComedorSolidario/ComedorSolidario-yoel/src/java/com/comedorsolidario/dao/ConfiguracionDAO.java`.

Modificadores: `[public]`. Padre: `com.comedorsolidario.dao.JdbcDAO`.

### Atributos declarados


### Constructores y métodos declarados

- `[public] ConfiguracionDAO()`.
- `[public, static] limite(c : Connection, clave : String) : int`.
- `[public] listar() : List<Map<String, Object>>`.
- `[public] guardar(activas : int, lote : int, actor : int) : void`.

Dependencias Java: `com.comedorsolidario.dao.JdbcDAO`.

## com.comedorsolidario.dao.DetalleRutaRecojoDAO

Fuente: `C:/Users/diego/OneDrive/Documentos/Soluciones Web/ComedorSolidario/ComedorSolidario-yoel/src/java/com/comedorsolidario/dao/DetalleRutaRecojoDAO.java`.

Modificadores: `[public]`. Padre: `com.comedorsolidario.dao.JdbcDAO`.

### Atributos declarados


### Constructores y métodos declarados

- `[public] DetalleRutaRecojoDAO()`.
- `[public] listar(ruta : int) : List<DetalleRutaRecojo>`.

Dependencias Java: `com.comedorsolidario.dao.JdbcDAO`, `com.comedorsolidario.model.DetalleRutaRecojo`.

## com.comedorsolidario.dao.DonacionDAO

Fuente: `C:/Users/diego/OneDrive/Documentos/Soluciones Web/ComedorSolidario/ComedorSolidario-yoel/src/java/com/comedorsolidario/dao/DonacionDAO.java`.

Modificadores: `[public]`. Padre: `com.comedorsolidario.dao.JdbcDAO`.

### Atributos declarados

- `[private, static, final] String SELECT`.

### Constructores y métodos declarados

- `[public] DonacionDAO()`.
- `[public] eliminar(id : int) : void`.
- `[public] listar(donanteId : Integer, estado : String) : List<Donacion>`.
- `[public] listarAdministracion(estado : String) : List<Donacion>`.
- `[public] cambiarVigencia(id : int, activo : boolean) : void`.
- `[public] buscar(id : int) : Donacion`.
- `[public] registrar(d : Donacion) : void`.
- `[public] registrar(c : Connection, d : Donacion) : void`.
- `[public, static] comprobarCupo(c : Connection, usuario : int, excluir : int) : void`.
- `[public] historial(usuario : int) : List<Donacion>`.
- `[public] actualizar(d : Donacion) : void`.
- `[public] darBaja(id : int) : void`.
- `[public] avanzar(id : int, estadoActual : String) : boolean`.
- `[public] resumen(donanteId : Integer) : Map<String, Long>`.
- `[private] map(rs : ResultSet) : Donacion`.

Dependencias Java: `com.comedorsolidario.dao.ConfiguracionDAO`, `com.comedorsolidario.dao.JdbcDAO`, `com.comedorsolidario.model.Donacion`, `com.comedorsolidario.util.ValidacionUtil`.

## com.comedorsolidario.dao.EntregaDAO

Fuente: `C:/Users/diego/OneDrive/Documentos/Soluciones Web/ComedorSolidario/ComedorSolidario-yoel/src/java/com/comedorsolidario/dao/EntregaDAO.java`.

Modificadores: `[public]`. Padre: `java.lang.Object`.

### Atributos declarados


### Constructores y métodos declarados

- `[public] EntregaDAO()`.
- `[public] aceptarAdministrador(donacion : int, usuario : int) : void`.
- `[public, static] actor(c : Connection, usuario : int) : Map<String, Object>`.
- `[public, static] administrador(c : Connection, usuario : int) : void`.
- `[public, static] comedor(c : Connection, usuario : int, comedor : int) : void`.
- `[public, static] evento(c : Connection, donacion : int, actor : int, estado : String, motivo : String) : void`.
- `[public] donaciones(usuario : int) : List<Map<String, Object>>`.
- `[public] eventos(usuario : int) : List<Map<String, Object>>`.
- `[public] incidencias(usuario : int) : List<Map<String, Object>>`.
- `[public] decidir(donacion : int, usuario : int, aceptar : boolean, motivo : String) : void`.
- `[public] recepcion(donacion : int, usuario : int, recibida : BigDecimal, constancia : String, observaciones : String) : void`.
- `[public] cancelar(donacion : int, usuario : int, motivo : String) : void`.
- `[public] acopio(donacion : int, usuario : int, salida : boolean, motivo : String) : void`.
- `[public] incidencia(donacion : int, usuario : int, detalle : String) : void`.
- `[public] resolver(incidencia : int, usuario : int, resolucion : String) : void`.

Dependencias Java: .

## com.comedorsolidario.dao.JdbcDAO

Fuente: `C:/Users/diego/OneDrive/Documentos/Soluciones Web/ComedorSolidario/ComedorSolidario-yoel/src/java/com/comedorsolidario/dao/JdbcDAO.java`.

Modificadores: `[public, abstract]`. Padre: `java.lang.Object`.

### Atributos declarados


### Constructores y métodos declarados

- `[public] JdbcDAO()`.
- `[protected] consultar(sql : String, mapper : Mapper<T>, parametros : Object[]) : List<T>`.
- `[protected] ejecutar(sql : String, parametros : Object[]) : int`.
- `[protected] insertar(sql : String, parametros : Object[]) : int`.
- `[protected] eliminarRegistro(sql : String, id : int, mensajeRelacionado : String) : void`.
- `[protected] contar(sql : String, parametros : Object[]) : long`.
- `[public, static] transaccion(trabajo : Trabajo<T>) : T`.
- `[public, static] cambio(cn : Connection, sql : String, args : Object[]) : int`.
- `[public, static] alta(cn : Connection, sql : String, args : Object[]) : int`.
- `[public, static] filas(cn : Connection, sql : String, args : Object[]) : List<Map<String, Object>>`.
- `[public, static] fila(cn : Connection, sql : String, args : Object[]) : Map<String, Object>`.
- `[private, static] asignar(ps : PreparedStatement, parametros : Object[]) : void`.

Dependencias Java: `com.comedorsolidario.dao.JdbcDAO.Mapper`, `com.comedorsolidario.dao.JdbcDAO.Trabajo`, `com.comedorsolidario.util.ConexionBD`.

## com.comedorsolidario.dao.JdbcDAO.Mapper

Fuente: `C:/Users/diego/OneDrive/Documentos/Soluciones Web/ComedorSolidario/ComedorSolidario-yoel/src/java/com/comedorsolidario/dao/JdbcDAO.java`.

Modificadores: `[protected]`. Padre: `none`.

Anotaciones: `@FunctionalInterface`.

### Atributos declarados


### Constructores y métodos declarados

- `[] map(rs : ResultSet) : T`.

Dependencias Java: .

## com.comedorsolidario.dao.JdbcDAO.Trabajo

Fuente: `C:/Users/diego/OneDrive/Documentos/Soluciones Web/ComedorSolidario/ComedorSolidario-yoel/src/java/com/comedorsolidario/dao/JdbcDAO.java`.

Modificadores: `[public]`. Padre: `none`.

Anotaciones: `@FunctionalInterface`.

### Atributos declarados


### Constructores y métodos declarados

- `[] ejecutar(cn : Connection) : T`.

Dependencias Java: .

## com.comedorsolidario.dao.LogisticaDAO

Fuente: `C:/Users/diego/OneDrive/Documentos/Soluciones Web/ComedorSolidario/ComedorSolidario-yoel/src/java/com/comedorsolidario/dao/LogisticaDAO.java`.

Modificadores: `[public]`. Padre: `java.lang.Object`.

### Atributos declarados


### Constructores y métodos declarados

- `[public] LogisticaDAO()`.
- `[public] registrar(d : Donacion, s : SolicitudRecojo) : void`.
- `[public] registrarMultiples(donaciones : List<Donacion>, s : SolicitudRecojo) : void`.
- `[private, static] auditar(c : Connection, donacion : int, admin : int, estado : String, motivo : String) : void`.
- `[public] recojo(id : int, accion : String, fecha : LocalDate, horario : String, responsable : String, nota : String, admin : int) : void`.
- `[public] cerrarDonacion(id : int, estado : String, motivo : String, admin : int) : void`.
- `[public] comportamiento(usuario : int) : List<Map<String, Object>>`.
- `[public] alertas() : List<Map<String, Object>>`.
- `[public] historialCuenta(usuario : int) : List<Map<String, Object>>`.
- `[public] cuenta(usuario : int, estado : String, motivo : String, admin : int) : void`.
- `[public] guardarDonador(u : Usuario, motivo : String, admin : int) : void`.
- `[public] crearRuta(r : RutaRecojo) : int`.
- `[public] parada(ruta : int, solicitud : int, orden : int, quitar : boolean, mixto : boolean) : void`.
- `[public] estadoRuta(ruta : int, estado : String) : void`.

Dependencias Java: `com.comedorsolidario.dao.ConfiguracionDAO`, `com.comedorsolidario.dao.DonacionDAO`, `com.comedorsolidario.dao.EntregaDAO`, `com.comedorsolidario.dao.RutaRecojoDAO`, `com.comedorsolidario.dao.SolicitudRecojoDAO`, `com.comedorsolidario.model.Donacion`, `com.comedorsolidario.model.RutaRecojo`, `com.comedorsolidario.model.SolicitudRecojo`, `com.comedorsolidario.model.Usuario`, `com.comedorsolidario.util.ValidacionUtil`.

## com.comedorsolidario.dao.NecesidadDAO

Fuente: `C:/Users/diego/OneDrive/Documentos/Soluciones Web/ComedorSolidario/ComedorSolidario-yoel/src/java/com/comedorsolidario/dao/NecesidadDAO.java`.

Modificadores: `[public]`. Padre: `com.comedorsolidario.dao.JdbcDAO`.

### Atributos declarados

- `[private, static, final] String SELECT`.

### Constructores y métodos declarados

- `[public] NecesidadDAO()`.
- `[public] gestionarPropia(n : Necesidad, usuario : int, accion : String) : void`.
- `[public] eliminar(id : int) : void`.
- `[public] listar(comedorId : Integer, activas : boolean) : List<Necesidad>`.
- `[public] buscar(id : int) : Necesidad`.
- `[public] guardar(n : Necesidad) : void`.
- `[public] cambiarEstado(id : int, estado : String) : void`.
- `[private] map(rs : ResultSet) : Necesidad`.

Dependencias Java: `com.comedorsolidario.dao.EntregaDAO`, `com.comedorsolidario.dao.JdbcDAO`, `com.comedorsolidario.model.Necesidad`.

## com.comedorsolidario.dao.ProductoDAO

Fuente: `C:/Users/diego/OneDrive/Documentos/Soluciones Web/ComedorSolidario/ComedorSolidario-yoel/src/java/com/comedorsolidario/dao/ProductoDAO.java`.

Modificadores: `[public]`. Padre: `com.comedorsolidario.dao.JdbcDAO`.

### Atributos declarados

- `[private, static, volatile] boolean catalogoVerificado`.

### Constructores y métodos declarados

- `[public] ProductoDAO()`.
- `[private] asegurarCatalogoBase() : void`.
- `[public] eliminar(id : int) : void`.
- `[public] listar() : List<Producto>`.
- `[public] listarActivos() : List<Producto>`.
- `[public] buscar(id : int) : Producto`.
- `[public] guardar(o : Producto) : void`.
- `[public] cambiarEstado(id : int, estado : String) : void`.
- `[private] map(rs : ResultSet) : Producto`.

Dependencias Java: `com.comedorsolidario.dao.JdbcDAO`, `com.comedorsolidario.model.Producto`.

## com.comedorsolidario.dao.PuntoAcopioDAO

Fuente: `C:/Users/diego/OneDrive/Documentos/Soluciones Web/ComedorSolidario/ComedorSolidario-yoel/src/java/com/comedorsolidario/dao/PuntoAcopioDAO.java`.

Modificadores: `[public]`. Padre: `com.comedorsolidario.dao.JdbcDAO`.

### Atributos declarados


### Constructores y métodos declarados

- `[public] PuntoAcopioDAO()`.
- `[public] listar(activos : boolean) : List<PuntoAcopio>`.
- `[public] buscar(id : int) : PuntoAcopio`.
- `[public] guardar(p : PuntoAcopio) : void`.
- `[public] estado(id : int, estado : String) : void`.
- `[public] eliminar(id : int) : void`.
- `[private] map(r : ResultSet) : PuntoAcopio`.

Dependencias Java: `com.comedorsolidario.dao.JdbcDAO`, `com.comedorsolidario.model.PuntoAcopio`.

## com.comedorsolidario.dao.RutaRecojoDAO

Fuente: `C:/Users/diego/OneDrive/Documentos/Soluciones Web/ComedorSolidario/ComedorSolidario-yoel/src/java/com/comedorsolidario/dao/RutaRecojoDAO.java`.

Modificadores: `[public]`. Padre: `com.comedorsolidario.dao.JdbcDAO`.

### Atributos declarados


### Constructores y métodos declarados

- `[public] RutaRecojoDAO()`.
- `[public] listar() : List<RutaRecojo>`.
- `[public] crear(r : RutaRecojo) : int`.

Dependencias Java: `com.comedorsolidario.dao.JdbcDAO`, `com.comedorsolidario.model.RutaRecojo`.

## com.comedorsolidario.dao.SolicitudRecojoDAO

Fuente: `C:/Users/diego/OneDrive/Documentos/Soluciones Web/ComedorSolidario/ComedorSolidario-yoel/src/java/com/comedorsolidario/dao/SolicitudRecojoDAO.java`.

Modificadores: `[public]`. Padre: `com.comedorsolidario.dao.JdbcDAO`.

### Atributos declarados


### Constructores y métodos declarados

- `[public] SolicitudRecojoDAO()`.
- `[public] listar(usuario : Integer, estado : String, distrito : String) : List<SolicitudRecojo>`.
- `[public] registrar(c : Connection, s : SolicitudRecojo) : void`.
- `[private] map(r : ResultSet) : SolicitudRecojo`.

Dependencias Java: `com.comedorsolidario.dao.JdbcDAO`, `com.comedorsolidario.model.SolicitudRecojo`.

## com.comedorsolidario.dao.UsuarioDAO

Fuente: `C:/Users/diego/OneDrive/Documentos/Soluciones Web/ComedorSolidario/ComedorSolidario-yoel/src/java/com/comedorsolidario/dao/UsuarioDAO.java`.

Modificadores: `[public]`. Padre: `com.comedorsolidario.dao.JdbcDAO`.

### Atributos declarados


### Constructores y métodos declarados

- `[public] UsuarioDAO()`.
- `[public] eliminar(id : int) : void`.
- `[public] buscarEmail(email : String) : Usuario`.
- `[public] buscar(id : int) : Usuario`.
- `[public] listar() : List<Usuario>`.
- `[public] registrar(u : Usuario) : void`.
- `[public] actualizarPerfil(u : Usuario) : void`.
- `[public] guardarAdministrado(u : Usuario) : void`.
- `[public] cambiarEstado(id : int, estado : String) : void`.
- `[public] totalDonadores() : long`.
- `[private] map(rs : ResultSet) : Usuario`.

Dependencias Java: `com.comedorsolidario.dao.JdbcDAO`, `com.comedorsolidario.model.Usuario`.

## com.comedorsolidario.filter.SeguridadFilter

Fuente: `C:/Users/diego/OneDrive/Documentos/Soluciones Web/ComedorSolidario/ComedorSolidario-yoel/src/java/com/comedorsolidario/filter/SeguridadFilter.java`.

Modificadores: `[public]`. Padre: `java.lang.Object`.

### Atributos declarados


### Constructores y métodos declarados

- `[public] SeguridadFilter()`.
- `[public] doFilter(request : ServletRequest, response : ServletResponse, chain : FilterChain) : void`.

Dependencias Java: `com.comedorsolidario.dao.ComedorDAO`, `com.comedorsolidario.dao.UsuarioDAO`, `com.comedorsolidario.model.Comedor`, `com.comedorsolidario.model.Usuario`.

## com.comedorsolidario.model.Campania

Fuente: `C:/Users/diego/OneDrive/Documentos/Soluciones Web/ComedorSolidario/ComedorSolidario-yoel/src/java/com/comedorsolidario/model/Campania.java`.

Modificadores: `[public]`. Padre: `java.lang.Object`.

### Atributos declarados

- `[private] int id`.
- `[private] int comedorId`.
- `[private] String nombre`.
- `[private] String descripcion`.
- `[private] LocalDate fechaInicio`.
- `[private] LocalDate fechaFin`.
- `[private] String estado`.

### Constructores y métodos declarados

- `[public] Campania()`.
- `[public] getId() : int`.
- `[public] setId(id : int) : void`.
- `[public] getComedorId() : int`.
- `[public] setComedorId(comedorId : int) : void`.
- `[public] getNombre() : String`.
- `[public] setNombre(nombre : String) : void`.
- `[public] getDescripcion() : String`.
- `[public] setDescripcion(descripcion : String) : void`.
- `[public] getFechaInicio() : LocalDate`.
- `[public] setFechaInicio(fechaInicio : LocalDate) : void`.
- `[public] getFechaFin() : LocalDate`.
- `[public] setFechaFin(fechaFin : LocalDate) : void`.
- `[public] getEstado() : String`.
- `[public] setEstado(estado : String) : void`.

Dependencias Java: .

## com.comedorsolidario.model.Comedor

Fuente: `C:/Users/diego/OneDrive/Documentos/Soluciones Web/ComedorSolidario/ComedorSolidario-yoel/src/java/com/comedorsolidario/model/Comedor.java`.

Modificadores: `[public]`. Padre: `java.lang.Object`.

### Atributos declarados

- `[private] int id`.
- `[private] String nombre`.
- `[private] String descripcion`.
- `[private] String direccion`.
- `[private] String zona`.
- `[private] String distrito`.
- `[private] String provincia`.
- `[private] String responsable`.
- `[private] String telefono`.
- `[private] String estado`.
- `[private] LocalDateTime fechaRegistro`.

### Constructores y métodos declarados

- `[public] Comedor()`.
- `[public] Comedor(id : int)`.
- `[public] getId() : int`.
- `[public] setId(id : int) : void`.
- `[public] getNombre() : String`.
- `[public] setNombre(nombre : String) : void`.
- `[public] getDescripcion() : String`.
- `[public] setDescripcion(descripcion : String) : void`.
- `[public] getDireccion() : String`.
- `[public] setDireccion(direccion : String) : void`.
- `[public] getZona() : String`.
- `[public] setZona(zona : String) : void`.
- `[public] getDistrito() : String`.
- `[public] setDistrito(distrito : String) : void`.
- `[public] getProvincia() : String`.
- `[public] setProvincia(provincia : String) : void`.
- `[public] getResponsable() : String`.
- `[public] setResponsable(responsable : String) : void`.
- `[public] getTelefono() : String`.
- `[public] setTelefono(telefono : String) : void`.
- `[public] getEstado() : String`.
- `[public] setEstado(estado : String) : void`.
- `[public] getFechaRegistro() : LocalDateTime`.
- `[public] setFechaRegistro(fechaRegistro : LocalDateTime) : void`.

Dependencias Java: .

## com.comedorsolidario.model.DetalleRutaRecojo

Fuente: `C:/Users/diego/OneDrive/Documentos/Soluciones Web/ComedorSolidario/ComedorSolidario-yoel/src/java/com/comedorsolidario/model/DetalleRutaRecojo.java`.

Modificadores: `[public]`. Padre: `java.lang.Object`.

### Atributos declarados

- `[private] int rutaId`.
- `[private] int solicitudId`.
- `[private] int orden`.
- `[private] String direccion`.
- `[private] String distrito`.
- `[private] String horario`.
- `[private] String responsable`.
- `[private] String estado`.
- `[private] String donador`.

### Constructores y métodos declarados

- `[public] DetalleRutaRecojo()`.
- `[public] getRutaId() : int`.
- `[public] setRutaId(value : int) : void`.
- `[public] getSolicitudId() : int`.
- `[public] setSolicitudId(value : int) : void`.
- `[public] getOrden() : int`.
- `[public] setOrden(value : int) : void`.
- `[public] getDireccion() : String`.
- `[public] setDireccion(value : String) : void`.
- `[public] getDistrito() : String`.
- `[public] setDistrito(value : String) : void`.
- `[public] getHorario() : String`.
- `[public] setHorario(value : String) : void`.
- `[public] getResponsable() : String`.
- `[public] setResponsable(value : String) : void`.
- `[public] getEstado() : String`.
- `[public] setEstado(value : String) : void`.
- `[public] getDonador() : String`.
- `[public] setDonador(value : String) : void`.

Dependencias Java: .

## com.comedorsolidario.model.Donacion

Fuente: `C:/Users/diego/OneDrive/Documentos/Soluciones Web/ComedorSolidario/ComedorSolidario-yoel/src/java/com/comedorsolidario/model/Donacion.java`.

Modificadores: `[public]`. Padre: `java.lang.Object`.

### Atributos declarados

- `[private] String modalidad`.
- `[private] Integer puntoAcopioId`.
- `[private] String puntoAcopioNombre`.
- `[private] String motivo`.
- `[private] String estadoRecojo`.
- `[private] boolean activo`.
- `[private] int id`.
- `[private] int donanteId`.
- `[private] int comedorId`.
- `[private] String tipo`.
- `[private] BigDecimal cantidad`.
- `[private] String unidad`.
- `[private] String descripcion`.
- `[private] String estado`.
- `[private] LocalDateTime fechaRegistro`.
- `[private] LocalDateTime fechaEntrega`.
- `[private] String comedorNombre`.
- `[private] String donanteNombre`.

### Constructores y métodos declarados

- `[public] getModalidad() : String`.
- `[public] setModalidad(v : String) : void`.
- `[public] getPuntoAcopioId() : Integer`.
- `[public] setPuntoAcopioId(v : Integer) : void`.
- `[public] getPuntoAcopioNombre() : String`.
- `[public] setPuntoAcopioNombre(v : String) : void`.
- `[public] getMotivo() : String`.
- `[public] setMotivo(v : String) : void`.
- `[public] getEstadoRecojo() : String`.
- `[public] setEstadoRecojo(v : String) : void`.
- `[public] isActivo() : boolean`.
- `[public] setActivo(activo : boolean) : void`.
- `[public] Donacion()`.
- `[public] Donacion(id : int)`.
- `[public] getId() : int`.
- `[public] setId(id : int) : void`.
- `[public] getDonanteId() : int`.
- `[public] setDonanteId(donanteId : int) : void`.
- `[public] getComedorId() : int`.
- `[public] setComedorId(comedorId : int) : void`.
- `[public] getTipo() : String`.
- `[public] setTipo(tipo : String) : void`.
- `[public] getCantidad() : BigDecimal`.
- `[public] setCantidad(cantidad : BigDecimal) : void`.
- `[public] getUnidad() : String`.
- `[public] setUnidad(unidad : String) : void`.
- `[public] getDescripcion() : String`.
- `[public] setDescripcion(descripcion : String) : void`.
- `[public] getEstado() : String`.
- `[public] setEstado(estado : String) : void`.
- `[public] getFechaRegistro() : LocalDateTime`.
- `[public] setFechaRegistro(fechaRegistro : LocalDateTime) : void`.
- `[public] getFechaEntrega() : LocalDateTime`.
- `[public] setFechaEntrega(fechaEntrega : LocalDateTime) : void`.
- `[public] getComedorNombre() : String`.
- `[public] setComedorNombre(comedorNombre : String) : void`.
- `[public] getDonanteNombre() : String`.
- `[public] setDonanteNombre(donanteNombre : String) : void`.

Dependencias Java: .

## com.comedorsolidario.model.Necesidad

Fuente: `C:/Users/diego/OneDrive/Documentos/Soluciones Web/ComedorSolidario/ComedorSolidario-yoel/src/java/com/comedorsolidario/model/Necesidad.java`.

Modificadores: `[public]`. Padre: `java.lang.Object`.

### Atributos declarados

- `[private] Integer productoId`.
- `[private] int id`.
- `[private] int comedorId`.
- `[private] String nombre`.
- `[private] String descripcion`.
- `[private] BigDecimal cantidadNecesaria`.
- `[private] String unidad`.
- `[private] String prioridad`.
- `[private] String estado`.
- `[private] String comedorNombre`.

### Constructores y métodos declarados

- `[public] getProductoId() : Integer`.
- `[public] setProductoId(productoId : Integer) : void`.
- `[public] Necesidad()`.
- `[public] Necesidad(id : int)`.
- `[public] getId() : int`.
- `[public] setId(id : int) : void`.
- `[public] getComedorId() : int`.
- `[public] setComedorId(comedorId : int) : void`.
- `[public] getNombre() : String`.
- `[public] setNombre(nombre : String) : void`.
- `[public] getDescripcion() : String`.
- `[public] setDescripcion(descripcion : String) : void`.
- `[public] getCantidadNecesaria() : BigDecimal`.
- `[public] setCantidadNecesaria(cantidadNecesaria : BigDecimal) : void`.
- `[public] getUnidad() : String`.
- `[public] setUnidad(unidad : String) : void`.
- `[public] getPrioridad() : String`.
- `[public] setPrioridad(prioridad : String) : void`.
- `[public] getEstado() : String`.
- `[public] setEstado(estado : String) : void`.
- `[public] getComedorNombre() : String`.
- `[public] setComedorNombre(comedorNombre : String) : void`.

Dependencias Java: .

## com.comedorsolidario.model.Producto

Fuente: `C:/Users/diego/OneDrive/Documentos/Soluciones Web/ComedorSolidario/ComedorSolidario-yoel/src/java/com/comedorsolidario/model/Producto.java`.

Modificadores: `[public]`. Padre: `java.lang.Object`.

### Atributos declarados

- `[private] int id`.
- `[private] String nombre`.
- `[private] String descripcion`.
- `[private] String unidad`.
- `[private] String estado`.

### Constructores y métodos declarados

- `[public] Producto()`.
- `[public] getId() : int`.
- `[public] setId(id : int) : void`.
- `[public] getNombre() : String`.
- `[public] setNombre(nombre : String) : void`.
- `[public] getDescripcion() : String`.
- `[public] setDescripcion(descripcion : String) : void`.
- `[public] getUnidad() : String`.
- `[public] setUnidad(unidad : String) : void`.
- `[public] getEstado() : String`.
- `[public] setEstado(estado : String) : void`.

Dependencias Java: .

## com.comedorsolidario.model.PuntoAcopio

Fuente: `C:/Users/diego/OneDrive/Documentos/Soluciones Web/ComedorSolidario/ComedorSolidario-yoel/src/java/com/comedorsolidario/model/PuntoAcopio.java`.

Modificadores: `[public]`. Padre: `java.lang.Object`.

### Atributos declarados

- `[private] int id`.
- `[private] String nombre`.
- `[private] String direccion`.
- `[private] String provincia`.
- `[private] String distrito`.
- `[private] String zona`.
- `[private] String referencia`.
- `[private] String horarios`.
- `[private] String responsable`.
- `[private] String telefono`.
- `[private] String estado`.

### Constructores y métodos declarados

- `[public] PuntoAcopio()`.
- `[public] getId() : int`.
- `[public] setId(value : int) : void`.
- `[public] getNombre() : String`.
- `[public] setNombre(value : String) : void`.
- `[public] getDireccion() : String`.
- `[public] setDireccion(value : String) : void`.
- `[public] getProvincia() : String`.
- `[public] setProvincia(value : String) : void`.
- `[public] getDistrito() : String`.
- `[public] setDistrito(value : String) : void`.
- `[public] getZona() : String`.
- `[public] setZona(value : String) : void`.
- `[public] getReferencia() : String`.
- `[public] setReferencia(value : String) : void`.
- `[public] getHorarios() : String`.
- `[public] setHorarios(value : String) : void`.
- `[public] getResponsable() : String`.
- `[public] setResponsable(value : String) : void`.
- `[public] getTelefono() : String`.
- `[public] setTelefono(value : String) : void`.
- `[public] getEstado() : String`.
- `[public] setEstado(value : String) : void`.

Dependencias Java: .

## com.comedorsolidario.model.ResumenProducto

Fuente: `C:/Users/diego/OneDrive/Documentos/Soluciones Web/ComedorSolidario/ComedorSolidario-yoel/src/java/com/comedorsolidario/model/ResumenProducto.java`.

Modificadores: `[public, final]`. Padre: `java.lang.Object`.

### Atributos declarados

- `[private, static, final] BigDecimal LITROS_POR_ENVASE`.
- `[private, final] String nombre`.
- `[private, final] String unidad`.
- `[private, final] BigDecimal cantidadTotal`.
- `[private, final] List<Necesidad> necesidades`.

### Constructores y métodos declarados

- `[public] ResumenProducto(nombre : String, unidad : String, necesidades : List<Necesidad>)`.
- `[public] getNombre() : String`.
- `[public] getUnidad() : String`.
- `[public] getCantidadTotal() : BigDecimal`.
- `[public] getNecesidades() : List<Necesidad>`.
- `[public] getEnvases20Litros() : BigDecimal`.
- `[public] getLitrosRestantes() : BigDecimal`.

Dependencias Java: `com.comedorsolidario.model.Necesidad`.

## com.comedorsolidario.model.RutaRecojo

Fuente: `C:/Users/diego/OneDrive/Documentos/Soluciones Web/ComedorSolidario/ComedorSolidario-yoel/src/java/com/comedorsolidario/model/RutaRecojo.java`.

Modificadores: `[public]`. Padre: `java.lang.Object`.

### Atributos declarados

- `[private] int id`.
- `[private] LocalDate fecha`.
- `[private] String distrito`.
- `[private] String horario`.
- `[private] String responsable`.
- `[private] String observaciones`.
- `[private] String estado`.

### Constructores y métodos declarados

- `[public] RutaRecojo()`.
- `[public] getId() : int`.
- `[public] setId(value : int) : void`.
- `[public] getFecha() : LocalDate`.
- `[public] setFecha(value : LocalDate) : void`.
- `[public] getDistrito() : String`.
- `[public] setDistrito(value : String) : void`.
- `[public] getHorario() : String`.
- `[public] setHorario(value : String) : void`.
- `[public] getResponsable() : String`.
- `[public] setResponsable(value : String) : void`.
- `[public] getObservaciones() : String`.
- `[public] setObservaciones(value : String) : void`.
- `[public] getEstado() : String`.
- `[public] setEstado(value : String) : void`.

Dependencias Java: .

## com.comedorsolidario.model.SolicitudRecojo

Fuente: `C:/Users/diego/OneDrive/Documentos/Soluciones Web/ComedorSolidario/ComedorSolidario-yoel/src/java/com/comedorsolidario/model/SolicitudRecojo.java`.

Modificadores: `[public]`. Padre: `java.lang.Object`.

### Atributos declarados

- `[private] int id`.
- `[private] int donacionId`.
- `[private] String direccion`.
- `[private] String provincia`.
- `[private] String distrito`.
- `[private] String zona`.
- `[private] String referencia`.
- `[private] String horarioPreferido`.
- `[private] String telefono`.
- `[private] String horarioProgramado`.
- `[private] String responsable`.
- `[private] String observaciones`.
- `[private] String estado`.
- `[private] String donador`.
- `[private] String email`.
- `[private] String descripcion`.
- `[private] String comedor`.
- `[private] LocalDate fechaPreferida`.
- `[private] LocalDate fechaProgramada`.

### Constructores y métodos declarados

- `[public] SolicitudRecojo()`.
- `[public] getId() : int`.
- `[public] setId(value : int) : void`.
- `[public] getDonacionId() : int`.
- `[public] setDonacionId(value : int) : void`.
- `[public] getDireccion() : String`.
- `[public] setDireccion(value : String) : void`.
- `[public] getProvincia() : String`.
- `[public] setProvincia(value : String) : void`.
- `[public] getDistrito() : String`.
- `[public] setDistrito(value : String) : void`.
- `[public] getZona() : String`.
- `[public] setZona(value : String) : void`.
- `[public] getReferencia() : String`.
- `[public] setReferencia(value : String) : void`.
- `[public] getHorarioPreferido() : String`.
- `[public] setHorarioPreferido(value : String) : void`.
- `[public] getTelefono() : String`.
- `[public] setTelefono(value : String) : void`.
- `[public] getHorarioProgramado() : String`.
- `[public] setHorarioProgramado(value : String) : void`.
- `[public] getResponsable() : String`.
- `[public] setResponsable(value : String) : void`.
- `[public] getObservaciones() : String`.
- `[public] setObservaciones(value : String) : void`.
- `[public] getEstado() : String`.
- `[public] setEstado(value : String) : void`.
- `[public] getDonador() : String`.
- `[public] setDonador(value : String) : void`.
- `[public] getEmail() : String`.
- `[public] setEmail(value : String) : void`.
- `[public] getDescripcion() : String`.
- `[public] setDescripcion(value : String) : void`.
- `[public] getComedor() : String`.
- `[public] setComedor(value : String) : void`.
- `[public] getFechaPreferida() : LocalDate`.
- `[public] setFechaPreferida(value : LocalDate) : void`.
- `[public] getFechaProgramada() : LocalDate`.
- `[public] setFechaProgramada(value : LocalDate) : void`.

Dependencias Java: .

## com.comedorsolidario.model.Usuario

Fuente: `C:/Users/diego/OneDrive/Documentos/Soluciones Web/ComedorSolidario/ComedorSolidario-yoel/src/java/com/comedorsolidario/model/Usuario.java`.

Modificadores: `[public]`. Padre: `java.lang.Object`.

### Atributos declarados

- `[private] int id`.
- `[private] String nombre`.
- `[private] String apellido`.
- `[private] String email`.
- `[private] String passwordHash`.
- `[private] String telefono`.
- `[private] String rol`.
- `[private] Integer comedorId`.
- `[private] String estado`.
- `[private] LocalDateTime fechaRegistro`.

### Constructores y métodos declarados

- `[public] getComedorId() : Integer`.
- `[public] setComedorId(comedorId : Integer) : void`.
- `[public] Usuario()`.
- `[public] Usuario(id : int)`.
- `[public] getId() : int`.
- `[public] setId(id : int) : void`.
- `[public] getNombre() : String`.
- `[public] setNombre(nombre : String) : void`.
- `[public] getApellido() : String`.
- `[public] setApellido(apellido : String) : void`.
- `[public] getEmail() : String`.
- `[public] setEmail(email : String) : void`.
- `[public] getPasswordHash() : String`.
- `[public] setPasswordHash(passwordHash : String) : void`.
- `[public] getTelefono() : String`.
- `[public] setTelefono(telefono : String) : void`.
- `[public] getRol() : String`.
- `[public] setRol(rol : String) : void`.
- `[public] getEstado() : String`.
- `[public] setEstado(estado : String) : void`.
- `[public] getFechaRegistro() : LocalDateTime`.
- `[public] setFechaRegistro(fechaRegistro : LocalDateTime) : void`.

Dependencias Java: .

## com.comedorsolidario.service.logistica.LogisticaService

Fuente: `C:/Users/diego/OneDrive/Documentos/Soluciones Web/ComedorSolidario/ComedorSolidario-yoel/src/java/com/comedorsolidario/service/logistica/LogisticaService.java`.

Modificadores: `[public]`. Padre: `java.lang.Object`.

Anotaciones: `@Service`.

### Atributos declarados

- `[private, final] LogisticaDAO dao`.

### Constructores y métodos declarados

- `[public] LogisticaService()`.
- `[public, static] hoy() : LocalDate`.
- `[public, static] fechaFutura(f : LocalDate) : void`.
- `[public, static] terminal(s : Object) : boolean`.
- `[public, static] siguienteRecojo(actual : String, accion : String) : String`.
- `[public] registrar(d : Donacion, s : SolicitudRecojo) : void`.
- `[public] registrarMultiples(donaciones : List<Donacion>, s : SolicitudRecojo) : void`.
- `[public] recojo(id : int, accion : String, fecha : LocalDate, horario : String, responsable : String, nota : String, admin : int) : void`.
- `[public] cerrarDonacion(id : int, estado : String, motivo : String, admin : int) : void`.
- `[public] comportamiento(usuario : int) : List<Map<String, Object>>`.
- `[public] alertas() : List<Map<String, Object>>`.
- `[public] historialCuenta(usuario : int) : List<Map<String, Object>>`.
- `[public] cuenta(usuario : int, estado : String, motivo : String, admin : int) : void`.
- `[public] guardarDonador(u : Usuario, motivo : String, admin : int) : void`.
- `[public] crearRuta(r : RutaRecojo) : int`.
- `[public] parada(ruta : int, solicitud : int, orden : int, quitar : boolean, mixto : boolean) : void`.
- `[public] estadoRuta(ruta : int, estado : String) : void`.

Dependencias Java: `com.comedorsolidario.dao.LogisticaDAO`, `com.comedorsolidario.model.Donacion`, `com.comedorsolidario.model.RutaRecojo`, `com.comedorsolidario.model.SolicitudRecojo`, `com.comedorsolidario.model.Usuario`.

## com.comedorsolidario.service.ResumenProductosService

Fuente: `C:/Users/diego/OneDrive/Documentos/Soluciones Web/ComedorSolidario/ComedorSolidario-yoel/src/java/com/comedorsolidario/service/ResumenProductosService.java`.

Modificadores: `[public, final]`. Padre: `java.lang.Object`.

### Atributos declarados


### Constructores y métodos declarados

- `[public] ResumenProductosService()`.
- `[public] buscar(necesidades : List<Necesidad>, nombre : String, unidad : String) : ResumenProducto`.
- `[public] resumir(necesidades : List<Necesidad>) : List<ResumenProducto>`.
- `[private] normalizar(valor : String) : String`.
- `[private] unidad(valor : String) : String`.

Dependencias Java: `com.comedorsolidario.model.Necesidad`, `com.comedorsolidario.model.ResumenProducto`.

## com.comedorsolidario.util.ConexionBD

Fuente: `C:/Users/diego/OneDrive/Documentos/Soluciones Web/ComedorSolidario/ComedorSolidario-yoel/src/java/com/comedorsolidario/util/ConexionBD.java`.

Modificadores: `[public, final]`. Padre: `java.lang.Object`.

### Atributos declarados

- `[private, static, final] Properties CONFIG`.

### Constructores y métodos declarados

- `[private] ConexionBD()`.
- `[private, static] valor(entorno : String, clave : String, defecto : String) : String`.
- `[public, static] getConnection() : Connection`.

Dependencias Java: .

## com.comedorsolidario.util.ImagenComedor

Fuente: `C:/Users/diego/OneDrive/Documentos/Soluciones Web/ComedorSolidario/ComedorSolidario-yoel/src/java/com/comedorsolidario/util/ImagenComedor.java`.

Modificadores: `[public]`. Padre: `java.lang.Object`.

### Atributos declarados

- `[public, static, final] long MAX_BYTES`.
- `[private, final] Path directorio`.

### Constructores y métodos declarados

- `[public] ImagenComedor()`.
- `[public] buscar(id : int) : Path`.
- `[public] preparar(foto : Part, predeterminada : boolean) : Path`.
- `[private] validar(foto : Part) : BufferedImage`.
- `[public] guardar(temporal : Path, id : int) : void`.

Dependencias Java: .

## com.comedorsolidario.util.PasswordUtil

Fuente: `C:/Users/diego/OneDrive/Documentos/Soluciones Web/ComedorSolidario/ComedorSolidario-yoel/src/java/com/comedorsolidario/util/PasswordUtil.java`.

Modificadores: `[public, final]`. Padre: `java.lang.Object`.

### Atributos declarados

- `[private, static, final] int ITERACIONES`.

### Constructores y métodos declarados

- `[private] PasswordUtil()`.
- `[public, static] hash(password : String) : String`.
- `[public, static] verificar(password : String, almacenado : String) : boolean`.
- `[private, static] derivar(password : String, sal : byte[], iteraciones : int) : byte[]`.

Dependencias Java: .

## com.comedorsolidario.util.UbicacionComedor

Fuente: `C:/Users/diego/OneDrive/Documentos/Soluciones Web/ComedorSolidario/ComedorSolidario-yoel/src/java/com/comedorsolidario/util/UbicacionComedor.java`.

Modificadores: `[public, final]`. Padre: `java.lang.Object`.

### Atributos declarados

- `[private, static, final] Map<String, List<String>> DISTRITOS`.

### Constructores y métodos declarados

- `[private] UbicacionComedor()`.
- `[public, static] distritos() : Map<String, List<String>>`.
- `[public, static] provincia(valor : String) : String`.
- `[public, static] distrito(provincia : String, valor : String) : String`.
- `[private, static] clave(valor : String) : String`.

Dependencias Java: .

## com.comedorsolidario.util.ValidacionUtil

Fuente: `C:/Users/diego/OneDrive/Documentos/Soluciones Web/ComedorSolidario/ComedorSolidario-yoel/src/java/com/comedorsolidario/util/ValidacionUtil.java`.

Modificadores: `[public, final]`. Padre: `java.lang.Object`.

### Atributos declarados


### Constructores y métodos declarados

- `[private] ValidacionUtil()`.
- `[public, static] texto(r : HttpServletRequest, campo : String, max : int, obligatorio : boolean) : String`.
- `[public, static] fecha(valor : String) : java.time.LocalDate`.
- `[public, static] id(valor : String) : int`.
- `[public, static] email(r : HttpServletRequest) : String`.
- `[public, static] telefono(valor : String) : String`.
- `[public, static] password(r : HttpServletRequest) : String`.
- `[public, static] cantidad(valor : String) : BigDecimal`.
- `[public, static] cantidad(valor : String, unidad : String) : BigDecimal`.
- `[public, static] opcion(valor : String, permitidas : String[]) : String`.

Dependencias Java: .
