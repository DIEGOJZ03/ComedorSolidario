# Modelo de datos actualizado y completo — Comedor Solidario T3

**Ampliación del 2 de diciembre:** los archivos e imágenes de esta carpeta son la captura anterior a la vinculación de responsables. La nueva migración `database/migracion_t3_responsables.sql` añade `comedores.responsable_id INT NULL UNIQUE`, FK a `usuarios.id`. El esquema completo pasa a 15 tablas, 135 columnas y 21 FK. Para obtener el modelo físico vigente, aplicar manualmente la migración y repetir Reverse Engineer en Workbench. El esquema anterior se conserva como antecedente; no representa ese vínculo nuevo.

Generado el 1 de diciembre de 2026 a partir de consultas de solo lectura a MySQL 8.4.10 y contrastado con las dos migraciones T3 del proyecto. No se modificaron las tablas ni los datos de la base habitual. No se exportaron registros personales ni contraseñas: únicamente nombres de campos y estructura.

## Qué modelo representa

Es el **modelo físico entidad–relación de la versión final del proyecto**, con **15 tablas, 134 columnas y 20 claves foráneas**. Incluye PK, FK, UNIQUE, tipos, nulabilidad y cardinalidades. Los ENUM se abrevian en las imágenes; todos sus valores y las restricciones CHECK, índices y valores predeterminados figuran en el diccionario y en el SQL de estructura.

La base habitual inspeccionada conserva seis tablas. La instancia de pruebas ya contiene las quince y se utilizó para extraer la estructura final. Por tanto, presentar este modelo como la estructura final del proyecto es correcto; afirmar que ya está aplicada en la base habitual sería incorrecto. Las diferencias exactas están en `contraste-base-habitual.md`.

## Archivos

| Archivo | Uso |
|---|---|
| `modelo-datos-completo.png` | Imagen de 2116 × 2645 píxeles para el informe. Incluye las 134 columnas. |
| `modelo-datos-completo.svg` | Mismo diagrama en formato vectorial, para ampliar e imprimir sin pixelación. |
| `modelo-datos-completo.puml` | Fuente editable en PlantUML. |
| `modelo-datos-resumen.png`, `.svg`, `.puml` | Vista de las quince tablas y sus PK/FK; útil para explicar las relaciones. No sustituye al modelo completo. |
| `diccionario-datos.md` | Todas las columnas, ENUM, PK/FK, índices, valores predeterminados y CHECK reales. |
| `estructura-completa-para-modelo.sql` | CREATE TABLE reales, ordenados por dependencias, para importar un modelo en Workbench. Sin filas de datos ni DROP. No es una migración para la base habitual. |
| `contraste-base-habitual.md` | Tablas, campos y ENUM pendientes de incorporar en la base habitual. |
| `esquema-habitual.json` | Metadatos de las seis tablas observadas en la base habitual. |
| `esquema-completo.json` | Metadatos de las quince tablas observadas en la instancia de pruebas con las mejoras. |

Las tablas verdes existen en la base habitual; las azules proceden de las migraciones T3. En `usuarios`, el rol COMEDOR se expresa en la misma columna ENUM `rol`, y `comedor_id` vincula la cuenta con su comedor; no existe una tabla independiente llamada roles. No se inventaron relaciones con una necesidad concreta, inventario o campaña que no estén respaldadas por claves foráneas reales.

## Abrirlo como modelo editable en MySQL Workbench

Esto importa un documento de modelo y no requiere migrar la base habitual:

1. Abrir MySQL Workbench y crear un modelo vacío con **File → New Model**.
2. Con la pestaña del modelo activa, seleccionar **File → Import → Reverse Engineer MySQL Create Script**.
3. Seleccionar `estructura-completa-para-modelo.sql`, codificación UTF-8, y marcar **Place imported objects on a diagram**.
4. Pulsar **Execute → Next → Finish**. En este asistente se analiza el script para construir el modelo; no se ejecuta contra la conexión habitual.
5. Abrir el EER Diagram y acomodar las tablas. Si el esquema del modelo tiene un nombre provisional, se puede renombrar a `comedor_solidario` dentro del documento.
6. Guardar con **File → Save Model** como `Modelo_ComedorSolidario_T3.mwb`.

No abrir este archivo de estructura en el editor SQL de la conexión habitual para ejecutarlo. Para actualizar esa base, los archivos correctos siguen siendo `database/migracion_t3_logistica.sql` y después `database/migracion_t3_comedor_entregas.sql`, aplicados manualmente con respaldo y Tomcat detenido.

Procedimiento oficial de importación de modelos: https://dev.mysql.com/doc/workbench/en/wb-reverse-engineer-create-script.html

## Relaciones que conviene explicar en el informe

- Un comedor puede tener varias cuentas COMEDOR, varias necesidades, varias campañas y muchas donaciones destinatarias.
- Un usuario DONADOR puede registrar muchas donaciones; la FK referencia usuarios y la aplicación comprueba el rol.
- Una donación puede tener cero o una solicitud de recojo y cero o una recepción definitiva: ambas tablas tienen `donacion_id` UNIQUE.
- Una donación puede tener varias incidencias y varios eventos históricos. Las incidencias identifican quién reporta y quién resuelve.
- Una ruta tiene varias paradas; una solicitud conserva sus asignaciones históricas. `solicitud_activa` generada y UNIQUE impide pertenecer a más de una ruta activa.
- La FK `receptor_id` identifica al usuario que recibe. El rol COMEDOR, la pertenencia al comedor, su vigencia y las transiciones de entrega se comprueban además en las transacciones DAO.
- `historial_donacion.administrador_id` conserva su nombre histórico, aunque registra al actor real ADMIN/COMEDOR/DONADOR. No se renombró una columna existente.

## Verificación

Se validó que el diagrama completo contenga las quince tablas, las 134 columnas y las veinte FK extraídas. Se compilaron ambas fuentes PlantUML a PNG y SVG y se revisó visualmente la imagen completa. El contraste verifica que no se haya omitido ninguna columna de las tablas habituales. Los cambios funcionales del proyecto no se modificaron para esta entrega.

Para regenerar: `verificacion/ExportarModeloDatos.java` obtiene solo metadatos mediante SELECT y SHOW CREATE TABLE; `verificacion/GenerarModeloDatos.ps1` produce los documentos desde esas exportaciones. La consulta JDBC se realiza en modo de solo lectura. Los diagramas se renderizaron con la instalación local de PlantUML, sin enviar la estructura a servidores externos.
