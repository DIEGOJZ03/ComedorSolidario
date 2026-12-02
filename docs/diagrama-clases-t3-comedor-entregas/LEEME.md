# Diagrama T3 actualizado a partir de la imagen presentada

Fecha: 2 de diciembre de 2026. Se utilizó la imagen del usuario como referencia visual: cajas azules, separación de atributos y operaciones, asociaciones del dominio y operaciones de aplicación en la parte inferior. Se revisaron los fuentes actuales; esta entrega no modifica funcionalidades ni MySQL.

## Archivos para entregar

- `clases-t3-comedor-entregas.png`: figura principal actualizada para el informe.
- `clases-t3-comedor-entregas.svg`: la misma figura, vectorial para ampliar o imprimir.
- `clases-t3-comedor-entregas.puml`: fuente PlantUML editable de esa figura.
- `operaciones-gestion-t3.png`, `.svg`, `.puml`: anexo de operaciones de gestión, con los DAO y servicios que realmente declaran registrar, listar, buscar, guardar, gestionar necesidades, coordinar y recibir.
- `firmas-metodos.md`: parámetros y retornos completos de los métodos del anexo y sus archivos fuente.

El diagrama principal contiene 15 clases seleccionadas: las 11 clases del modelo, ResumenProductosService, LogisticaService, EntregaDAO y ConfiguracionDAO. Es una vista de negocio y sus operaciones principales, no la vista exhaustiva de 57 tipos técnicos que se había entregado antes. Las multiplicidades se conservan en las asociaciones por ID. El anexo permite mostrar los CRUD sin atribuir operaciones ficticias a los beans.

## Cambios de comedor y entregas

1. `Usuario.rol` admite ADMIN, DONADOR y COMEDOR. Sigue siendo String en Java; no son subclases ni clases enum nuevas.
2. `Usuario.comedorId` asigna la cuenta al comedor. Un comedor puede tener varias cuentas; una cuenta COMEDOR conserva su asignación histórica. No se añadió un usuarioId ficticio al bean Comedor.
3. `EntregaDAO.decidir(...)` permite al comedor destinatario aceptar/rechazar. `recepcion(...)` comprueba rol, asignación, vigencia, estado previo, cantidad real, referencia de constancia y observaciones.
4. La recepción confirmada es el cierre final. DIRECTA requiere aceptación; RECOJO requiere RECOGIDO por ADMIN; ACOPIO requiere ingreso y traslado registrados. Solo COMEDOR confirma la recepción final. El donador no puede hacerlo.
5. Se distingue recepción TOTAL de PARCIAL. Una recepción parcial registra la cantidad efectiva y abre una incidencia. El comedor puede reportar otras incidencias y ADMIN resolverlas dejando historial.
6. `EntregaDAO.cancelar(...)` permite al donador cancelar antes de programación o custodia. Las consultas muestran únicamente sus propios registros o los de su comedor, según el rol.
7. `ConfiguracionDAO` muestra y guarda límites administrables; `LogisticaService` conserva la coordinación de recojos/rutas y la gestión administrativa de cuentas. Su método guardarDonador mantiene el nombre histórico aunque ahora también gestiona cuentas COMEDOR.

Las constancias, incidencias y eventos son filas de MySQL consultadas como mapas JDBC. No se dibujaron clases Java RecepcionDonacion, IncidenciaEntrega o EnvioDonacion inexistentes. El detalle de columnas de esas tablas pertenece al modelo de datos ya entregado.

## Ajustes respecto a la imagen anterior

La imagen sirve como diseño conceptual, pero algunos elementos no coincidían con la implementación. No se copiaron como si estuvieran programados:

| Elemento de la imagen | Representación en esta actualización |
|---|---|
| Usuario.dni, verificado y verificarDonador | No aparecen: no existen esos campos/método ni verificación de DNI. La aplicación comprueba cuenta activa, rol, contacto y límites, sin simular verificación externa. |
| Comedor.usuarioId | Se representa la asignación real mediante Usuario.comedorId. |
| Necesidad con tipo, fechaInicio y fechaFin | Se usan sus campos reales; las fechas de convocatoria corresponden a Campania. |
| DetalleNecesidad y DetalleDonacion | No hay clases ni tablas con esos nombres. La cantidad de la necesidad está en Necesidad; el aporte está en Donacion. No se inventó una relación de donación con una necesidad específica. |
| EnvioDonacion | No existe como clase. Acopio conserva eventos de ingreso/traslado y EntregaDAO confirma la recepción final; RECOJO mantiene SolicitudRecojo y sus paradas. |
| DonacionService | No existe. Se muestran LogisticaService y EntregaDAO como responsables reales de las operaciones seleccionadas. |
| ResumenProducto.totalRequerido/totalCubierto y getPendiente | Se muestran nombre, unidad, cantidadTotal y necesidades, más los cálculos de envases/litros realmente implementados. No es inventario ni cobertura automática de necesidades. |
| registrar/actualizar/desactivar dentro de los beans | Se muestran en los DAO y servicios correspondientes del anexo. Los beans contienen atributos y accesores, no SQL ni operaciones CRUD. |

## Cómo presentar ambos diagramas

En el informe, colocar primero la figura principal con las entidades y el rol COMEDOR. Después colocar el anexo de operaciones para explicar registrar/listar/editar y el ciclo de entregas. El archivo SVG admite zoom sin pixelación. Para una sola página con todas las clases, usar orientación horizontal y suficiente tamaño; no reducir la imagen hasta que los textos resulten ilegibles.

Las firmas gráficas `metodo(...)` abrevian parámetros, no inventan sobrecargas. Las firmas completas están en el anexo de texto. Se omiten getters/setters triviales excepto los de comedorId para destacar la ampliación. Las dependencias de LogisticaService con los DAO específicos pasan por LogisticaDAO; el anexo muestra esa delegación.

## Verificación

Todos los nombres de clases y operaciones se contrastaron con la extracción sintáctica/semántica de los fuentes Java. El generador falla si se pide un método inexistente. Se compilaron las dos fuentes PlantUML a PNG y SVG y se revisó visualmente la distribución de la figura principal. No se modificaron los fuentes de la aplicación ni se ejecutaron migraciones o pruebas de negocio para crear estos documentos.

Generador reproducible: `verificacion/GenerarDiagramaT3.ps1`. Usa la extracción `docs/diagrama-clases-actualizado/clases-reales.json`, contrastada con los archivos actuales sin modificaciones posteriores.
