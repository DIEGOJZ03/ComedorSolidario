# Correspondencia entre operaciones del diseño y código actual

Este es un modelo de clases de diseño con operaciones de negocio en cada entidad. Las operaciones delegadas NO se declaran actualmente en los beans Java: las ejecutan controladores, DAO y servicios. Algunas tienen un nombre conceptual más claro que el método compartido de implementación. No se modificó la aplicación para trasladarlas a los beans.

| Clase de diseño | Operación mostrada | Implementación real | Firma real |
|---|---|---|---|
| Usuario | `registrar` | `UsuarioDAO.registrar` | `registrar(u : Usuario) : void` |
| Usuario | `listar` | `UsuarioDAO.listar` | `listar() : List<Usuario>` |
| Usuario | `buscar` | `UsuarioDAO.buscar` | `buscar(id : int) : Usuario` |
| Usuario | `actualizarPerfil` | `UsuarioDAO.actualizarPerfil` | `actualizarPerfil(u : Usuario) : void` |
| Usuario | `crearCuentaComedor` | `LogisticaService.guardarDonador` | `guardarDonador(u : Usuario, motivo : String, admin : int) : void` |
| Usuario | `cambiarEstado` | `LogisticaService.cuenta` | `cuenta(usuario : int, estado : String, motivo : String, admin : int) : void` |
| Usuario | `eliminar` | `UsuarioDAO.eliminar` | `eliminar(id : int) : void` |
| Comedor | `registrar` | `ComedorDAO.guardar` | `guardar(c : Comedor) : void` |
| Comedor | `listar` | `ComedorDAO.listar` | `listar(soloActivos : boolean, zona : String, distrito : String, provincia : String) : List<Comedor>` |
| Comedor | `verDetalle` | `ComedorDAO.buscar` | `buscar(id : int) : Comedor` |
| Comedor | `actualizar` | `ComedorDAO.guardar` | `guardar(c : Comedor) : void` |
| Comedor | `cambiarEstado` | `ComedorDAO.cambiarEstado` | `cambiarEstado(id : int, estado : String) : void` |
| Comedor | `eliminar` | `ComedorDAO.eliminar` | `eliminar(id : int) : void` |
| Comedor | `aceptarDonacion` | `EntregaDAO.decidir` | `decidir(donacion : int, usuario : int, aceptar : boolean, motivo : String) : void` |
| Comedor | `rechazarDonacion` | `EntregaDAO.decidir` | `decidir(donacion : int, usuario : int, aceptar : boolean, motivo : String) : void` |
| Comedor | `confirmarRecepcion` | `EntregaDAO.recepcion` | `recepcion(donacion : int, usuario : int, recibida : BigDecimal, constancia : String, observaciones : String) : void` |
| Comedor | `reportarIncidencia` | `EntregaDAO.incidencia` | `incidencia(donacion : int, usuario : int, detalle : String) : void` |
| Necesidad | `registrar` | `NecesidadDAO.guardar` | `guardar(n : Necesidad) : void` |
| Necesidad | `listar` | `NecesidadDAO.listar` | `listar(comedorId : Integer, activas : boolean) : List<Necesidad>` |
| Necesidad | `verDetalle` | `NecesidadDAO.buscar` | `buscar(id : int) : Necesidad` |
| Necesidad | `actualizar` | `NecesidadDAO.guardar` | `guardar(n : Necesidad) : void` |
| Necesidad | `gestionarNecesidadPropia` | `NecesidadDAO.gestionarPropia` | `gestionarPropia(n : Necesidad, usuario : int, accion : String) : void` |
| Necesidad | `cambiarEstado` | `NecesidadDAO.cambiarEstado` | `cambiarEstado(id : int, estado : String) : void` |
| Necesidad | `eliminar` | `NecesidadDAO.eliminar` | `eliminar(id : int) : void` |
| Producto | `registrar` | `ProductoDAO.guardar` | `guardar(o : Producto) : void` |
| Producto | `listar` | `ProductoDAO.listar` | `listar() : List<Producto>` |
| Producto | `listarActivos` | `ProductoDAO.listarActivos` | `listarActivos() : List<Producto>` |
| Producto | `verDetalle` | `ProductoDAO.buscar` | `buscar(id : int) : Producto` |
| Producto | `actualizar` | `ProductoDAO.guardar` | `guardar(o : Producto) : void` |
| Producto | `cambiarEstado` | `ProductoDAO.cambiarEstado` | `cambiarEstado(id : int, estado : String) : void` |
| Producto | `eliminar` | `ProductoDAO.eliminar` | `eliminar(id : int) : void` |
| Donacion | `registrar` | `LogisticaService.registrar` | `registrar(d : Donacion, s : SolicitudRecojo) : void` |
| Donacion | `listar` | `DonacionDAO.listar` | `listar(donanteId : Integer, estado : String) : List<Donacion>` |
| Donacion | `verDetalle` | `DonacionDAO.buscar` | `buscar(id : int) : Donacion` |
| Donacion | `actualizarPendiente` | `DonacionDAO.actualizar` | `actualizar(d : Donacion) : void` |
| Donacion | `aceptar` | `EntregaDAO.decidir` | `decidir(donacion : int, usuario : int, aceptar : boolean, motivo : String) : void` |
| Donacion | `rechazar` | `EntregaDAO.decidir` | `decidir(donacion : int, usuario : int, aceptar : boolean, motivo : String) : void` |
| Donacion | `cancelar` | `EntregaDAO.cancelar` | `cancelar(donacion : int, usuario : int, motivo : String) : void` |
| Donacion | `confirmarRecepcion` | `EntregaDAO.recepcion` | `recepcion(donacion : int, usuario : int, recibida : BigDecimal, constancia : String, observaciones : String) : void` |
| Donacion | `consultarHistorial` | `DonacionDAO.historial` | `historial(usuario : int) : List<Donacion>` |
| Donacion | `consultarTrazabilidad` | `EntregaDAO.eventos` | `eventos(usuario : int) : List<Map<String, Object>>` |
| Donacion | `cambiarVigencia` | `DonacionDAO.cambiarVigencia` | `cambiarVigencia(id : int, activo : boolean) : void` |
| Campania | `registrar` | `CampaniaDAO.guardar` | `guardar(o : Campania) : void` |
| Campania | `listar` | `CampaniaDAO.listar` | `listar() : List<Campania>` |
| Campania | `verDetalle` | `CampaniaDAO.buscar` | `buscar(id : int) : Campania` |
| Campania | `actualizar` | `CampaniaDAO.guardar` | `guardar(o : Campania) : void` |
| Campania | `cambiarEstado` | `CampaniaDAO.cambiarEstado` | `cambiarEstado(id : int, estado : String) : void` |
| Campania | `eliminar` | `CampaniaDAO.eliminar` | `eliminar(id : int) : void` |
| ResumenProducto | `getCantidadTotal` | `ResumenProducto.getCantidadTotal` | `getCantidadTotal() : BigDecimal` |
| ResumenProducto | `getNecesidades` | `ResumenProducto.getNecesidades` | `getNecesidades() : List<Necesidad>` |
| ResumenProducto | `getEnvases20Litros` | `ResumenProducto.getEnvases20Litros` | `getEnvases20Litros() : BigDecimal` |
| ResumenProducto | `getLitrosRestantes` | `ResumenProducto.getLitrosRestantes` | `getLitrosRestantes() : BigDecimal` |
| PuntoAcopio | `registrar` | `PuntoAcopioDAO.guardar` | `guardar(p : PuntoAcopio) : void` |
| PuntoAcopio | `listar` | `PuntoAcopioDAO.listar` | `listar(activos : boolean) : List<PuntoAcopio>` |
| PuntoAcopio | `verDetalle` | `PuntoAcopioDAO.buscar` | `buscar(id : int) : PuntoAcopio` |
| PuntoAcopio | `actualizar` | `PuntoAcopioDAO.guardar` | `guardar(p : PuntoAcopio) : void` |
| PuntoAcopio | `cambiarEstado` | `PuntoAcopioDAO.estado` | `estado(id : int, estado : String) : void` |
| PuntoAcopio | `eliminar` | `PuntoAcopioDAO.eliminar` | `eliminar(id : int) : void` |
| PuntoAcopio | `registrarIngreso` | `EntregaDAO.acopio` | `acopio(donacion : int, usuario : int, salida : boolean, motivo : String) : void` |
| PuntoAcopio | `registrarSalida` | `EntregaDAO.acopio` | `acopio(donacion : int, usuario : int, salida : boolean, motivo : String) : void` |
| SolicitudRecojo | `solicitar` | `SolicitudRecojoDAO.registrar` | `registrar(c : Connection, s : SolicitudRecojo) : void` |
| SolicitudRecojo | `listar` | `SolicitudRecojoDAO.listar` | `listar(usuario : Integer, estado : String, distrito : String) : List<SolicitudRecojo>` |
| SolicitudRecojo | `aceptar` | `LogisticaService.recojo` | `recojo(id : int, accion : String, fecha : LocalDate, horario : String, responsable : String, nota : String, admin : int) : void` |
| SolicitudRecojo | `programar` | `LogisticaService.recojo` | `recojo(id : int, accion : String, fecha : LocalDate, horario : String, responsable : String, nota : String, admin : int) : void` |
| SolicitudRecojo | `marcarRecogido` | `LogisticaService.recojo` | `recojo(id : int, accion : String, fecha : LocalDate, horario : String, responsable : String, nota : String, admin : int) : void` |
| SolicitudRecojo | `completarPorRecepcion` | `EntregaDAO.recepcion` | `recepcion(donacion : int, usuario : int, recibida : BigDecimal, constancia : String, observaciones : String) : void` |
| SolicitudRecojo | `rechazar` | `LogisticaService.recojo` | `recojo(id : int, accion : String, fecha : LocalDate, horario : String, responsable : String, nota : String, admin : int) : void` |
| SolicitudRecojo | `cancelar` | `LogisticaService.recojo` | `recojo(id : int, accion : String, fecha : LocalDate, horario : String, responsable : String, nota : String, admin : int) : void` |
| SolicitudRecojo | `registrarIncumplimiento` | `LogisticaService.recojo` | `recojo(id : int, accion : String, fecha : LocalDate, horario : String, responsable : String, nota : String, admin : int) : void` |
| RutaRecojo | `planificar` | `LogisticaService.crearRuta` | `crearRuta(r : RutaRecojo) : int` |
| RutaRecojo | `listar` | `RutaRecojoDAO.listar` | `listar() : List<RutaRecojo>` |
| RutaRecojo | `agregarParada` | `LogisticaService.parada` | `parada(ruta : int, solicitud : int, orden : int, quitar : boolean, mixto : boolean) : void` |
| RutaRecojo | `quitarParada` | `LogisticaService.parada` | `parada(ruta : int, solicitud : int, orden : int, quitar : boolean, mixto : boolean) : void` |
| RutaRecojo | `reordenarParada` | `LogisticaService.parada` | `parada(ruta : int, solicitud : int, orden : int, quitar : boolean, mixto : boolean) : void` |
| RutaRecojo | `iniciar` | `LogisticaService.estadoRuta` | `estadoRuta(ruta : int, estado : String) : void` |
| RutaRecojo | `completar` | `LogisticaService.estadoRuta` | `estadoRuta(ruta : int, estado : String) : void` |
| RutaRecojo | `cancelar` | `LogisticaService.estadoRuta` | `estadoRuta(ruta : int, estado : String) : void` |
| DetalleRutaRecojo | `listarParadas` | `DetalleRutaRecojoDAO.listar` | `listar(ruta : int) : List<DetalleRutaRecojo>` |
| DetalleRutaRecojo | `asignarParada` | `LogisticaService.parada` | `parada(ruta : int, solicitud : int, orden : int, quitar : boolean, mixto : boolean) : void` |
| DetalleRutaRecojo | `cambiarOrden` | `LogisticaService.parada` | `parada(ruta : int, solicitud : int, orden : int, quitar : boolean, mixto : boolean) : void` |
| DetalleRutaRecojo | `quitarParada` | `LogisticaService.parada` | `parada(ruta : int, solicitud : int, orden : int, quitar : boolean, mixto : boolean) : void` |

## Condiciones que se conservan

- registrar y actualizar pueden usar guardar: ID cero crea; ID existente edita. Eliminar solo se permite si no hay referencias y el registro no está protegido.
- crearCuentaComedor se resuelve mediante guardarDonador, nombre histórico del servicio. Solo ADMIN crea esa cuenta y asigna un comedor; el rol/asignación no se cambian en cuentas existentes.
- aceptar/rechazar usan decidir con aceptar=true/false y motivo. confirmarRecepcion usa recepcion con cantidad real, constancia y observaciones; requiere COMEDOR destinatario activo.
- registrarIngreso/registrarSalida de PuntoAcopio usan acopio con salida=false/true sobre una donación destinada a ese punto. No son entradas de inventario ni una tabla EnvioDonacion.
- Las operaciones de SolicitudRecojo usan recojo con la acción aceptar, programar, recoger, rechazar, cancelar o incumplir. completarPorRecepcion usa recepcion del comedor; no permite que ADMIN cierre por su cuenta.
- Las operaciones de RutaRecojo usan estadoRuta con EN_PROCESO, COMPLETADA o CANCELADA; completar exige solicitudes ya cerradas. Asignar/quitar/reordenar paradas usa parada, respetando el estado de la ruta, orden, fecha y responsable.
- ResumenProducto muestra cuatro getters realmente declarados en ese bean; los otros métodos de las entidades son operaciones conceptuales delegadas.
- El donador solo cancela su propio aporte antes de programación/custodia. Los cambios administrativos de estado mantienen sus restricciones y auditoría.