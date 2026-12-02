# Diagrama de clases actualizado — Comedor Solidario

Generado el 1 de diciembre de 2026 a partir de los fuentes actuales en `src/java`. No se modificó ninguna funcionalidad ni se consultó o cambió MySQL para elaborar estos diagramas.

## Qué archivo utilizar

| Diagrama | Contenido | Uso |
|---|---|---|
| `clases-modelo-informe` | Las 11 clases del paquete model, todos sus atributos, constructores, operaciones calculadas y relaciones con cardinalidades. Omite accesores triviales get/set/is. | Figura principal del modelo de clases para el informe. Disposición horizontal. |
| `clases-proyecto-completo` | Las 55 clases principales y las 2 interfaces internas: 57 tipos del proyecto, 122 atributos y 495 operaciones, incluidos constructores, accesores y métodos privados/protegidos. Herencia y dependencias reales entre paquetes. | Anexo técnico completo. Es muy extenso; utilizar SVG para ampliar y leer detalles. |
| `clases-controladores` | Controladores Servlet, controlador Spring MVC, configuración y filtro de seguridad, con sus operaciones y dependencias internas. | Explicar control y seguridad por separado. |
| `clases-persistencia` | DAO, servicios, interfaces internas de JdbcDAO y utilidades, con sus atributos, operaciones y dependencias internas. | Explicar persistencia y lógica transaccional. |

Cada diagrama tiene versiones `.puml` (fuente PlantUML editable), `.png` (imagen) y `.svg` (imagen vectorial). El SVG permite ampliar sin pixelación. El diagrama técnico completo requiere zoom; no debe reducirse a una página A4 si se pretende leer cada método. Los diagramas por módulos ayudan a distribuir el anexo en varias figuras.

`clases-reales.json` contiene la extracción de atributos, métodos, tipos, anotaciones, herencia y dependencias. `inventario-clases.md` detalla las firmas y el archivo fuente de cada tipo. Se incluyen los constructores implícitos que javac incorpora a clases sin constructor explícito. No se incluyen métodos heredados de Object ni todas las clases de las bibliotecas externas; HttpServlet y Filter se identifican como tipos externos Jakarta.

## Clases del modelo

`Usuario`, `Comedor`, `Donacion`, `Necesidad`, `Producto`, `Campania`, `PuntoAcopio`, `SolicitudRecojo`, `RutaRecojo`, `DetalleRutaRecojo` y `ResumenProducto`.

- ADMIN, DONADOR y COMEDOR son valores de `Usuario.rol`, de tipo Java String. No son subclases y no se inventó herencia entre roles.
- `Usuario.comedorId` es Integer y representa una asignación opcional en el modelo; la aplicación exige comedor asignado a una cuenta COMEDOR.
- Las asociaciones de las entidades persistidas se implementan mediante identificadores. El diagrama las etiqueta como ID; no afirma que existan referencias Java de tipo objeto donde solo hay un entero.
- `ResumenProducto` es una proyección calculada, no una tabla de inventario. Mantiene una lista de Necesidad; la misma instancia puede usarse en varias proyecciones, por eso se representa agregación compartida.
- Las relaciones de donación/recojo, ruta/paradas y asignación de comedor se contrastaron con los identificadores de los beans y las relaciones reales del esquema. La pertenencia a una única ruta activa es una regla de persistencia, no una herencia entre clases.

## Mejoras actuales reflejadas

Se incluyen `PortalComedorServlet`, `EntregaServlet`, `ConfiguracionServlet`, `EntregaDAO`, `ConfiguracionDAO` y el campo `Usuario.comedorId`, además de las clases anteriores. La recepción definitiva corresponde a la cuenta COMEDOR destinataria; la lógica transaccional está en EntregaDAO.

No hay clases Java independientes llamadas RecepcionDonacion, IncidenciaEntrega o Configuracion. Esas estructuras se consultan mediante mapas JDBC en EntregaDAO y ConfiguracionDAO. Sus tablas aparecen en el modelo de datos, pero no se dibujan como clases ficticias aquí.

Spring MVC está realmente implementado en `LogisticaController`, `LogisticaConfig` y `LogisticaService`. Los demás controladores conservan Servlets con `BaseServlet`/`HttpServlet`. Los estereotipos del diagrama distinguen ambos. LogisticaDAO y EntregaDAO utilizan las funciones transaccionales estáticas de JdbcDAO y no heredan de él; se muestran dependencias, no una herencia inexistente. Los demás DAO muestran su herencia cuando está declarada en el código.

## Notación

- `+`: público; `-`: privado; `#`: protegido; `~`: acceso de paquete.
- Miembro subrayado: static.
- Triángulo con línea continua: herencia; triángulo con línea discontinua: implementación de interfaz.
- Línea punteada: dependencia de un tipo Java observada en el fuente.
- Línea continua con multiplicidades: asociación del modelo mediante ID; rombo blanco: agregación compartida.

Las asociaciones por ID son relaciones semánticas del dominio, no atributos adicionales del código. Las flechas de dependencia no representan por sí solas el recorrido de una petición HTTP: para ese objetivo existe el diagrama MVC y de secuencia del proyecto.

## Verificación y reproducción

Se analizaron 55 archivos con el árbol sintáctico y semántico de javac, `--release 21`, sin ejecutar las clases ni escribir archivos .class. El análisis finalizó sin errores. Se comprobó que todos los tipos y atributos extraídos aparecen en el PlantUML completo, y se verificaron los conteos: 57 tipos propios, 122 atributos y 495 operaciones. Las cuatro fuentes PlantUML se renderizaron correctamente a SVG/PNG y se revisó visualmente la vista del modelo.

Herramientas de reproducción: `verificacion/ExportarClasesUml.java` y `verificacion/GenerarClasesUml.ps1`. La extracción usa el classpath del proyecto y el Servlet API proporcionado por Tomcat. El render utiliza la instalación local de PlantUML; no se envió el código a un servicio externo.

El programa y las credenciales permanecen sin cambios por esta entrega. Las pruebas funcionales previas pertenecen al desarrollo de COMEDOR y entregas; aquí se verificaron las fuentes y los diagramas, sin repetir operaciones de negocio.
