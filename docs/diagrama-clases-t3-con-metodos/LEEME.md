# Diagrama T3 con métodos en cada clase

Actualizado el 2 de diciembre de 2026, conservando el estilo del diagrama presentado por el usuario.

## Archivos

- `clases-t3-con-metodos.png`: imagen para el informe, con atributos y operaciones de negocio dentro de cada entidad.
- `clases-t3-con-metodos.svg`: versión vectorial para ampliar o imprimir.
- `clases-t3-con-metodos.puml`: PlantUML editable y autocontenido.
- `correspondencia-metodos.md`: equivalencia de cada operación conceptual con los métodos realmente implementados, sus parámetros y sus clases responsables.

## Alcance y lectura correcta

Esta versión es un **diagrama de clases de diseño del dominio**, no una extracción literal de las firmas declaradas en cada bean Java. Se muestran 81 operaciones de negocio dentro de las once entidades. Se mantienen además las cuatro clases de servicios/DAO del diagrama anterior con sus operaciones existentes.

Por ejemplo, Comedor muestra registrar, listar, verDetalle, actualizar, cambiarEstado, eliminar, aceptarDonacion, rechazarDonacion, confirmarRecepcion y reportarIncidencia. En el código estas responsabilidades se resuelven mediante ComedorDAO y EntregaDAO, con controladores y comprobaciones de permisos. No se agregaron métodos ficticios a los archivos Java para que coincidieran con el dibujo.

Algunos nombres del diseño son alias que hacen legible la función: registrar y actualizar se implementan con guardar; aceptar/rechazar con decidir; registrarIngreso/registrarSalida con acopio. El documento de correspondencia evita confundirlos con métodos literalmente declarados en Comedor.java o Donacion.java. Para una vista literal de la implementación se conservan los diagramas anteriores en `docs/diagrama-clases-actualizado/`.

## Reglas actualizadas

- ADMIN gestiona CRUD generales y crea cuentas COMEDOR, asignándolas al comedor al crearlas. La asignación histórica de una cuenta existente se conserva.
- COMEDOR gestiona sus necesidades y los aportes destinados a su comedor; confirma cantidad recibida, constancia y observaciones, o reporta incidencias.
- DONADOR consulta sus propios aportes y puede cancelarlos antes de programación o custodia. Nunca confirma su propia recepción.
- Recogida, custodia/traslado de acopio y recepción final son pasos distintos. La recepción parcial registra la cantidad efectiva y abre una incidencia.
- La ruta se completa tras el cierre de sus solicitudes. Las paradas solo se modifican según las reglas ya implementadas.
- No se añadieron DNI, verificación externa, GPS, SMS ni clases de entrega inexistentes en Java. Las tablas de constancias/incidencias siguen consultándose mediante mapas en EntregaDAO.

Se comprobó que cada entidad tenga operaciones y que cada una cuente con respaldo en un método real del proyecto. Ambas imágenes se renderizaron a partir del PlantUML y se revisó visualmente la versión PNG. Esta tarea modifica únicamente documentación y herramientas de generación del diagrama, sin cambiar funcionalidades ni MySQL.
