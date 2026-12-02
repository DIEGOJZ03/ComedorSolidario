# Contraste con la base habitual

Consulta de solo lectura del 1 de diciembre de 2026. La base habitual tiene 6 tablas y el modelo final 15. No se aplicaron migraciones en la base habitual.

- Tabla pendiente de incorporar: `configuracion`.
- Tabla pendiente de incorporar: `detalle_ruta_recojo`.
- Tipo pendiente de ampliar: `donaciones.estado`: `enum('PENDIENTE','ACEPTADA','ENTREGADA')` → `enum('PENDIENTE','ACEPTADA','ENTREGADA','PROGRAMADA','RECHAZADA','CANCELADA','INCUMPLIDA')`.
- Columna pendiente de incorporar: `donaciones.modalidad` (`enum('DIRECTA','ACOPIO','RECOJO')`).
- Columna pendiente de incorporar: `donaciones.punto_acopio_id` (`int`).
- Columna pendiente de incorporar: `donaciones.motivo` (`varchar(1000)`).
- Tabla pendiente de incorporar: `historial_donacion`.
- Tabla pendiente de incorporar: `historial_usuario`.
- Tabla pendiente de incorporar: `incidencias_entrega`.
- Tabla pendiente de incorporar: `puntos_acopio`.
- Tabla pendiente de incorporar: `recepciones_donacion`.
- Tabla pendiente de incorporar: `rutas_recojo`.
- Tabla pendiente de incorporar: `solicitudes_recojo`.
- Tipo pendiente de ampliar: `usuarios.rol`: `enum('ADMIN','DONADOR')` → `enum('ADMIN','DONADOR','COMEDOR')`.
- Columna pendiente de incorporar: `usuarios.comedor_id` (`int`).

Orden de migración: `database/migracion_t3_logistica.sql`, después `database/migracion_t3_comedor_entregas.sql`. Aplicación manual con respaldo y Tomcat detenido. No ejecutar el instalador inicial ni este DDL de documentación sobre la base habitual.