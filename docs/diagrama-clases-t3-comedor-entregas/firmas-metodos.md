# Firmas de métodos mostrados en los diagramas

Extraídas del código real, sin asignar operaciones DAO a los beans del modelo. Las vistas gráficas abrevian los parámetros para conservar legibilidad.

## UsuarioDAO

Archivo: `C:/Users/diego/OneDrive/Documentos/Soluciones Web/ComedorSolidario/ComedorSolidario-yoel/src/java/com/comedorsolidario/dao/UsuarioDAO.java`.

- `eliminar(id : int) : void`.
- `buscarEmail(email : String) : Usuario`.
- `buscar(id : int) : Usuario`.
- `listar() : List<Usuario>`.
- `registrar(u : Usuario) : void`.
- `actualizarPerfil(u : Usuario) : void`.

## ComedorDAO

Archivo: `C:/Users/diego/OneDrive/Documentos/Soluciones Web/ComedorSolidario/ComedorSolidario-yoel/src/java/com/comedorsolidario/dao/ComedorDAO.java`.

- `eliminar(id : int) : void`.
- `listar(soloActivos : boolean, zona : String, distrito : String, provincia : String) : List<Comedor>`.
- `buscar(id : int) : Comedor`.
- `guardar(c : Comedor) : void`.
- `cambiarEstado(id : int, estado : String) : void`.

## NecesidadDAO

Archivo: `C:/Users/diego/OneDrive/Documentos/Soluciones Web/ComedorSolidario/ComedorSolidario-yoel/src/java/com/comedorsolidario/dao/NecesidadDAO.java`.

- `gestionarPropia(n : Necesidad, usuario : int, accion : String) : void`.
- `eliminar(id : int) : void`.
- `listar(comedorId : Integer, activas : boolean) : List<Necesidad>`.
- `buscar(id : int) : Necesidad`.
- `guardar(n : Necesidad) : void`.
- `cambiarEstado(id : int, estado : String) : void`.

## ProductoDAO

Archivo: `C:/Users/diego/OneDrive/Documentos/Soluciones Web/ComedorSolidario/ComedorSolidario-yoel/src/java/com/comedorsolidario/dao/ProductoDAO.java`.

- `eliminar(id : int) : void`.
- `listar() : List<Producto>`.
- `listarActivos() : List<Producto>`.
- `buscar(id : int) : Producto`.
- `guardar(o : Producto) : void`.
- `cambiarEstado(id : int, estado : String) : void`.

## CampaniaDAO

Archivo: `C:/Users/diego/OneDrive/Documentos/Soluciones Web/ComedorSolidario/ComedorSolidario-yoel/src/java/com/comedorsolidario/dao/CampaniaDAO.java`.

- `eliminar(id : int) : void`.
- `listar() : List<Campania>`.
- `buscar(id : int) : Campania`.
- `guardar(o : Campania) : void`.
- `cambiarEstado(id : int, estado : String) : void`.

## DonacionDAO

Archivo: `C:/Users/diego/OneDrive/Documentos/Soluciones Web/ComedorSolidario/ComedorSolidario-yoel/src/java/com/comedorsolidario/dao/DonacionDAO.java`.

- `listar(donanteId : Integer, estado : String) : List<Donacion>`.
- `cambiarVigencia(id : int, activo : boolean) : void`.
- `buscar(id : int) : Donacion`.
- `registrar(d : Donacion) : void`.
- `registrar(c : Connection, d : Donacion) : void`.
- `comprobarCupo(c : Connection, usuario : int, excluir : int) : void`.
- `actualizar(d : Donacion) : void`.

## PuntoAcopioDAO

Archivo: `C:/Users/diego/OneDrive/Documentos/Soluciones Web/ComedorSolidario/ComedorSolidario-yoel/src/java/com/comedorsolidario/dao/PuntoAcopioDAO.java`.

- `listar(activos : boolean) : List<PuntoAcopio>`.
- `buscar(id : int) : PuntoAcopio`.
- `guardar(p : PuntoAcopio) : void`.
- `estado(id : int, estado : String) : void`.
- `eliminar(id : int) : void`.

## SolicitudRecojoDAO

Archivo: `C:/Users/diego/OneDrive/Documentos/Soluciones Web/ComedorSolidario/ComedorSolidario-yoel/src/java/com/comedorsolidario/dao/SolicitudRecojoDAO.java`.

- `listar(usuario : Integer, estado : String, distrito : String) : List<SolicitudRecojo>`.
- `registrar(c : Connection, s : SolicitudRecojo) : void`.

## RutaRecojoDAO

Archivo: `C:/Users/diego/OneDrive/Documentos/Soluciones Web/ComedorSolidario/ComedorSolidario-yoel/src/java/com/comedorsolidario/dao/RutaRecojoDAO.java`.

- `listar() : List<RutaRecojo>`.
- `crear(r : RutaRecojo) : int`.

## DetalleRutaRecojoDAO

Archivo: `C:/Users/diego/OneDrive/Documentos/Soluciones Web/ComedorSolidario/ComedorSolidario-yoel/src/java/com/comedorsolidario/dao/DetalleRutaRecojoDAO.java`.

- `listar(ruta : int) : List<DetalleRutaRecojo>`.

## EntregaDAO

Archivo: `C:/Users/diego/OneDrive/Documentos/Soluciones Web/ComedorSolidario/ComedorSolidario-yoel/src/java/com/comedorsolidario/dao/EntregaDAO.java`.

- `donaciones(usuario : int) : List<Map<String, Object>>`.
- `eventos(usuario : int) : List<Map<String, Object>>`.
- `incidencias(usuario : int) : List<Map<String, Object>>`.
- `decidir(donacion : int, usuario : int, aceptar : boolean, motivo : String) : void`.
- `recepcion(donacion : int, usuario : int, recibida : BigDecimal, constancia : String, observaciones : String) : void`.
- `cancelar(donacion : int, usuario : int, motivo : String) : void`.
- `acopio(donacion : int, usuario : int, salida : boolean, motivo : String) : void`.
- `incidencia(donacion : int, usuario : int, detalle : String) : void`.
- `resolver(incidencia : int, usuario : int, resolucion : String) : void`.

## ConfiguracionDAO

Archivo: `C:/Users/diego/OneDrive/Documentos/Soluciones Web/ComedorSolidario/ComedorSolidario-yoel/src/java/com/comedorsolidario/dao/ConfiguracionDAO.java`.

- `limite(c : Connection, clave : String) : int`.
- `listar() : List<Map<String, Object>>`.
- `guardar(activas : int, lote : int, actor : int) : void`.

## LogisticaService

Archivo: `C:/Users/diego/OneDrive/Documentos/Soluciones Web/ComedorSolidario/ComedorSolidario-yoel/src/java/com/comedorsolidario/service/logistica/LogisticaService.java`.

- `registrar(d : Donacion, s : SolicitudRecojo) : void`.
- `registrarMultiples(donaciones : List<Donacion>, s : SolicitudRecojo) : void`.
- `recojo(id : int, accion : String, fecha : LocalDate, horario : String, responsable : String, nota : String, admin : int) : void`.
- `cuenta(usuario : int, estado : String, motivo : String, admin : int) : void`.
- `guardarDonador(u : Usuario, motivo : String, admin : int) : void`.
- `crearRuta(r : RutaRecojo) : int`.
- `parada(ruta : int, solicitud : int, orden : int, quitar : boolean, mixto : boolean) : void`.
- `estadoRuta(ruta : int, estado : String) : void`.

## ResumenProductosService

Archivo: `C:/Users/diego/OneDrive/Documentos/Soluciones Web/ComedorSolidario/ComedorSolidario-yoel/src/java/com/comedorsolidario/service/ResumenProductosService.java`.

- `buscar(necesidades : List<Necesidad>, nombre : String, unidad : String) : ResumenProducto`.
- `resumir(necesidades : List<Necesidad>) : List<ResumenProducto>`.

## LogisticaDAO

Archivo: `C:/Users/diego/OneDrive/Documentos/Soluciones Web/ComedorSolidario/ComedorSolidario-yoel/src/java/com/comedorsolidario/dao/LogisticaDAO.java`.

- `registrar(d : Donacion, s : SolicitudRecojo) : void`.
- `registrarMultiples(donaciones : List<Donacion>, s : SolicitudRecojo) : void`.
- `recojo(id : int, accion : String, fecha : LocalDate, horario : String, responsable : String, nota : String, admin : int) : void`.
- `guardarDonador(u : Usuario, motivo : String, admin : int) : void`.
- `crearRuta(r : RutaRecojo) : int`.
- `parada(ruta : int, solicitud : int, orden : int, quitar : boolean, mixto : boolean) : void`.
- `estadoRuta(ruta : int, estado : String) : void`.
