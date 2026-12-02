# Diccionario de datos — Comedor Solidario T3

Modelo físico final: 15 tablas, 134 columnas y 20 claves foráneas, obtenido con SELECT de information_schema y SHOW CREATE TABLE de MySQL 8.4.10. No se exportaron filas de usuarios ni donaciones. La estructura final está aplicada en la instancia de pruebas, no en la base habitual.

Los ENUM aparecen abreviados como ENUM en las imágenes para conservar legibilidad; aquí se muestran todos sus valores. Las reglas de propietario y rol se validan además en la aplicación, no se deducen solamente de una FK.

## campanias

Motor: InnoDB. Intercalación: utf8mb4_unicode_ci.

| Campo | Tipo real | Admite NULL | Claves | Valor predeterminado / extra |
|---|---|---|---|---|
| `id` | `int` | No | PK | Sin valor explícito / NULL si es nullable; auto_increment |
| `comedor_id` | `int` | No | FK | Sin valor explícito / NULL si es nullable |
| `nombre` | `varchar(100)` | No |  | Sin valor explícito / NULL si es nullable |
| `descripcion` | `varchar(1000)` | No |  | Sin valor explícito / NULL si es nullable |
| `fecha_inicio` | `date` | No |  | Sin valor explícito / NULL si es nullable |
| `fecha_fin` | `date` | No |  | Sin valor explícito / NULL si es nullable |
| `estado` | `enum('ACTIVO','INACTIVO')` | No |  | ACTIVO |

**Índices y claves:**

- `fk_campania_comedor`: INDEX (`comedor_id`).
- `PRIMARY`: PK (`id`).

**Claves foráneas:**

- `comedor_id` → `comedores.id` (`fk_campania_comedor`). ON DELETE NO ACTION; ON UPDATE NO ACTION.

**CHECK:**

- `chk_campania_fechas`: `(`fecha_fin` >= `fecha_inicio`)`.

## comedores

Motor: InnoDB. Intercalación: utf8mb4_unicode_ci.

| Campo | Tipo real | Admite NULL | Claves | Valor predeterminado / extra |
|---|---|---|---|---|
| `id` | `int` | No | PK | Sin valor explícito / NULL si es nullable; auto_increment |
| `nombre` | `varchar(120)` | No |  | Sin valor explícito / NULL si es nullable |
| `descripcion` | `varchar(1500)` | No |  | Sin valor explícito / NULL si es nullable |
| `direccion` | `varchar(200)` | No |  | Sin valor explícito / NULL si es nullable |
| `zona` | `varchar(80)` | No |  | Sin valor explícito / NULL si es nullable |
| `distrito` | `varchar(100)` | No |  | Sin valor explícito / NULL si es nullable |
| `provincia` | `varchar(100)` | No |  | Sin valor explícito / NULL si es nullable |
| `responsable` | `varchar(120)` | No |  | Sin valor explícito / NULL si es nullable |
| `telefono` | `varchar(20)` | No |  | Sin valor explícito / NULL si es nullable |
| `estado` | `enum('ACTIVO','INACTIVO')` | No |  | ACTIVO |
| `fecha_registro` | `datetime` | No |  | CURRENT_TIMESTAMP; DEFAULT_GENERATED |

**Índices y claves:**

- `idx_ubicacion`: INDEX (`provincia, distrito, zona`).
- `PRIMARY`: PK (`id`).

## configuracion

Motor: InnoDB. Intercalación: utf8mb4_unicode_ci.

| Campo | Tipo real | Admite NULL | Claves | Valor predeterminado / extra |
|---|---|---|---|---|
| `clave` | `varchar(60)` | No | PK | Sin valor explícito / NULL si es nullable |
| `valor` | `int` | No |  | Sin valor explícito / NULL si es nullable |
| `actualizado_por` | `int` | Sí | FK | Sin valor explícito / NULL si es nullable |
| `fecha` | `datetime` | No |  | CURRENT_TIMESTAMP; DEFAULT_GENERATED on update CURRENT_TIMESTAMP |

**Índices y claves:**

- `actualizado_por`: INDEX (`actualizado_por`).
- `PRIMARY`: PK (`clave`).

**Claves foráneas:**

- `actualizado_por` → `usuarios.id` (`configuracion_ibfk_1`). ON DELETE NO ACTION; ON UPDATE NO ACTION.

## detalle_ruta_recojo

Motor: InnoDB. Intercalación: utf8mb4_unicode_ci.

| Campo | Tipo real | Admite NULL | Claves | Valor predeterminado / extra |
|---|---|---|---|---|
| `ruta_id` | `int` | No | PK FK | Sin valor explícito / NULL si es nullable |
| `solicitud_id` | `int` | No | PK FK | Sin valor explícito / NULL si es nullable |
| `orden` | `int` | No |  | Sin valor explícito / NULL si es nullable |
| `activa` | `tinyint(1)` | No |  | 1 |
| `solicitud_activa` | `int` | Sí | UQ | Sin valor explícito / NULL si es nullable; STORED GENERATED; expresión: (case when `activa` then `solicitud_id` else NULL end) |
| `fecha_registro` | `datetime` | No |  | CURRENT_TIMESTAMP; DEFAULT_GENERATED |

**Índices y claves:**

- `fk_parada_solicitud`: INDEX (`solicitud_id`).
- `PRIMARY`: PK (`ruta_id, solicitud_id`).
- `uq_solicitud_ruta_activa`: UNIQUE (`solicitud_activa`).

**Claves foráneas:**

- `ruta_id` → `rutas_recojo.id` (`fk_parada_ruta`). ON DELETE NO ACTION; ON UPDATE NO ACTION.
- `solicitud_id` → `solicitudes_recojo.id` (`fk_parada_solicitud`). ON DELETE NO ACTION; ON UPDATE NO ACTION.

**CHECK:**

- `chk_parada_orden`: `(`orden` > 0)`.

## donaciones

Motor: InnoDB. Intercalación: utf8mb4_unicode_ci.

| Campo | Tipo real | Admite NULL | Claves | Valor predeterminado / extra |
|---|---|---|---|---|
| `id` | `int` | No | PK | Sin valor explícito / NULL si es nullable; auto_increment |
| `donante_id` | `int` | No | FK | Sin valor explícito / NULL si es nullable |
| `comedor_id` | `int` | No | FK | Sin valor explícito / NULL si es nullable |
| `tipo` | `enum('ALIMENTOS','UTENSILIOS','DINERO','OTROS')` | No |  | Sin valor explícito / NULL si es nullable |
| `cantidad` | `decimal(12,2)` | No |  | Sin valor explícito / NULL si es nullable |
| `unidad` | `varchar(30)` | No |  | Sin valor explícito / NULL si es nullable |
| `descripcion` | `varchar(1000)` | No |  | Sin valor explícito / NULL si es nullable |
| `estado` | `enum('PENDIENTE','ACEPTADA','ENTREGADA','PROGRAMADA','RECHAZADA','CANCELADA','INCUMPLIDA')` | No |  | PENDIENTE |
| `fecha_registro` | `datetime` | No |  | CURRENT_TIMESTAMP; DEFAULT_GENERATED |
| `fecha_entrega` | `datetime` | Sí |  | Sin valor explícito / NULL si es nullable |
| `activo` | `tinyint(1)` | No |  | 1 |
| `modalidad` | `enum('DIRECTA','ACOPIO','RECOJO')` | No |  | DIRECTA |
| `punto_acopio_id` | `int` | Sí | FK | Sin valor explícito / NULL si es nullable |
| `motivo` | `varchar(1000)` | No |  | Cadena vacía |

**Índices y claves:**

- `fk_donacion_acopio`: INDEX (`punto_acopio_id`).
- `fk_donacion_comedor`: INDEX (`comedor_id`).
- `idx_donador_cupo`: INDEX (`donante_id, activo, estado`).
- `idx_donante_fecha`: INDEX (`donante_id, fecha_registro`).
- `idx_estado`: INDEX (`estado`).
- `PRIMARY`: PK (`id`).

**Claves foráneas:**

- `punto_acopio_id` → `puntos_acopio.id` (`fk_donacion_acopio`). ON DELETE NO ACTION; ON UPDATE NO ACTION.
- `comedor_id` → `comedores.id` (`fk_donacion_comedor`). ON DELETE NO ACTION; ON UPDATE NO ACTION.
- `donante_id` → `usuarios.id` (`fk_donacion_usuario`). ON DELETE NO ACTION; ON UPDATE NO ACTION.

**CHECK:**

- `chk_donacion_cantidad`: `(`cantidad` > 0)`.
- `chk_entrega`: `(((`estado` = _utf8mb4\'ENTREGADA\') and (`fecha_entrega` is not null)) or ((`estado` <> _utf8mb4\'ENTREGADA\') and (`fecha_entrega` is null)))`.

## historial_donacion

Motor: InnoDB. Intercalación: utf8mb4_unicode_ci.

| Campo | Tipo real | Admite NULL | Claves | Valor predeterminado / extra |
|---|---|---|---|---|
| `id` | `int` | No | PK | Sin valor explícito / NULL si es nullable; auto_increment |
| `donacion_id` | `int` | No | FK | Sin valor explícito / NULL si es nullable |
| `administrador_id` | `int` | No | FK | Sin valor explícito / NULL si es nullable |
| `estado` | `varchar(30)` | No |  | Sin valor explícito / NULL si es nullable |
| `motivo` | `varchar(1000)` | No |  | Sin valor explícito / NULL si es nullable |
| `fecha` | `datetime` | No |  | CURRENT_TIMESTAMP; DEFAULT_GENERATED |

**Índices y claves:**

- `administrador_id`: INDEX (`administrador_id`).
- `idx_historial_donacion`: INDEX (`donacion_id, fecha`).
- `PRIMARY`: PK (`id`).

**Claves foráneas:**

- `donacion_id` → `donaciones.id` (`historial_donacion_ibfk_1`). ON DELETE NO ACTION; ON UPDATE NO ACTION.
- `administrador_id` → `usuarios.id` (`historial_donacion_ibfk_2`). ON DELETE NO ACTION; ON UPDATE NO ACTION.

## historial_usuario

Motor: InnoDB. Intercalación: utf8mb4_unicode_ci.

| Campo | Tipo real | Admite NULL | Claves | Valor predeterminado / extra |
|---|---|---|---|---|
| `id` | `int` | No | PK | Sin valor explícito / NULL si es nullable; auto_increment |
| `usuario_id` | `int` | No | FK | Sin valor explícito / NULL si es nullable |
| `administrador_id` | `int` | No | FK | Sin valor explícito / NULL si es nullable |
| `estado` | `varchar(20)` | No |  | Sin valor explícito / NULL si es nullable |
| `motivo` | `varchar(1000)` | No |  | Sin valor explícito / NULL si es nullable |
| `fecha` | `datetime` | No |  | CURRENT_TIMESTAMP; DEFAULT_GENERATED |

**Índices y claves:**

- `administrador_id`: INDEX (`administrador_id`).
- `PRIMARY`: PK (`id`).
- `usuario_id`: INDEX (`usuario_id`).

**Claves foráneas:**

- `usuario_id` → `usuarios.id` (`historial_usuario_ibfk_1`). ON DELETE NO ACTION; ON UPDATE NO ACTION.
- `administrador_id` → `usuarios.id` (`historial_usuario_ibfk_2`). ON DELETE NO ACTION; ON UPDATE NO ACTION.

## incidencias_entrega

Motor: InnoDB. Intercalación: utf8mb4_unicode_ci.

| Campo | Tipo real | Admite NULL | Claves | Valor predeterminado / extra |
|---|---|---|---|---|
| `id` | `int` | No | PK | Sin valor explícito / NULL si es nullable; auto_increment |
| `donacion_id` | `int` | No | FK | Sin valor explícito / NULL si es nullable |
| `reportado_por` | `int` | No | FK | Sin valor explícito / NULL si es nullable |
| `detalle` | `varchar(1000)` | No |  | Sin valor explícito / NULL si es nullable |
| `estado` | `enum('ABIERTA','RESUELTA')` | No |  | ABIERTA |
| `resolucion` | `varchar(1000)` | No |  | Cadena vacía |
| `resuelto_por` | `int` | Sí | FK | Sin valor explícito / NULL si es nullable |
| `fecha` | `datetime` | No |  | CURRENT_TIMESTAMP; DEFAULT_GENERATED |
| `fecha_resolucion` | `datetime` | Sí |  | Sin valor explícito / NULL si es nullable |

**Índices y claves:**

- `donacion_id`: INDEX (`donacion_id`).
- `PRIMARY`: PK (`id`).
- `reportado_por`: INDEX (`reportado_por`).
- `resuelto_por`: INDEX (`resuelto_por`).

**Claves foráneas:**

- `donacion_id` → `donaciones.id` (`incidencias_entrega_ibfk_1`). ON DELETE NO ACTION; ON UPDATE NO ACTION.
- `reportado_por` → `usuarios.id` (`incidencias_entrega_ibfk_2`). ON DELETE NO ACTION; ON UPDATE NO ACTION.
- `resuelto_por` → `usuarios.id` (`incidencias_entrega_ibfk_3`). ON DELETE NO ACTION; ON UPDATE NO ACTION.

## necesidades

Motor: InnoDB. Intercalación: utf8mb4_unicode_ci.

| Campo | Tipo real | Admite NULL | Claves | Valor predeterminado / extra |
|---|---|---|---|---|
| `id` | `int` | No | PK | Sin valor explícito / NULL si es nullable; auto_increment |
| `comedor_id` | `int` | No | FK | Sin valor explícito / NULL si es nullable |
| `nombre` | `varchar(100)` | No |  | Sin valor explícito / NULL si es nullable |
| `descripcion` | `varchar(1000)` | No |  | Sin valor explícito / NULL si es nullable |
| `cantidad_necesaria` | `decimal(12,2)` | No |  | Sin valor explícito / NULL si es nullable |
| `unidad` | `varchar(30)` | No |  | Sin valor explícito / NULL si es nullable |
| `prioridad` | `enum('ALTA','MEDIA','BAJA')` | No |  | Sin valor explícito / NULL si es nullable |
| `estado` | `enum('ACTIVA','INACTIVA')` | No |  | ACTIVA |
| `producto_id` | `int` | Sí | FK | Sin valor explícito / NULL si es nullable |

**Índices y claves:**

- `fk_necesidad_comedor`: INDEX (`comedor_id`).
- `fk_necesidad_producto`: INDEX (`producto_id`).
- `PRIMARY`: PK (`id`).

**Claves foráneas:**

- `comedor_id` → `comedores.id` (`fk_necesidad_comedor`). ON DELETE NO ACTION; ON UPDATE NO ACTION.
- `producto_id` → `productos.id` (`fk_necesidad_producto`). ON DELETE NO ACTION; ON UPDATE NO ACTION.

**CHECK:**

- `chk_necesidad_cantidad`: `(`cantidad_necesaria` > 0)`.

## productos

Motor: InnoDB. Intercalación: utf8mb4_unicode_ci.

| Campo | Tipo real | Admite NULL | Claves | Valor predeterminado / extra |
|---|---|---|---|---|
| `id` | `int` | No | PK | Sin valor explícito / NULL si es nullable; auto_increment |
| `nombre` | `varchar(100)` | No |  | Sin valor explícito / NULL si es nullable |
| `descripcion` | `varchar(1000)` | No |  | Sin valor explícito / NULL si es nullable |
| `unidad` | `varchar(30)` | No |  | Sin valor explícito / NULL si es nullable |
| `estado` | `enum('ACTIVO','INACTIVO')` | No |  | ACTIVO |

**Índices y claves:**

- `PRIMARY`: PK (`id`).

## puntos_acopio

Motor: InnoDB. Intercalación: utf8mb4_unicode_ci.

| Campo | Tipo real | Admite NULL | Claves | Valor predeterminado / extra |
|---|---|---|---|---|
| `id` | `int` | No | PK | Sin valor explícito / NULL si es nullable; auto_increment |
| `nombre` | `varchar(120)` | No |  | Sin valor explícito / NULL si es nullable |
| `direccion` | `varchar(200)` | No |  | Sin valor explícito / NULL si es nullable |
| `provincia` | `varchar(100)` | No |  | Sin valor explícito / NULL si es nullable |
| `distrito` | `varchar(100)` | No |  | Sin valor explícito / NULL si es nullable |
| `zona` | `varchar(80)` | No |  | Sin valor explícito / NULL si es nullable |
| `referencia` | `varchar(250)` | No |  | Sin valor explícito / NULL si es nullable |
| `horarios` | `varchar(200)` | No |  | Sin valor explícito / NULL si es nullable |
| `responsable` | `varchar(120)` | No |  | Sin valor explícito / NULL si es nullable |
| `telefono` | `varchar(20)` | No |  | Sin valor explícito / NULL si es nullable |
| `estado` | `enum('ACTIVO','INACTIVO')` | No |  | ACTIVO |
| `fecha_registro` | `datetime` | No |  | CURRENT_TIMESTAMP; DEFAULT_GENERATED |

**Índices y claves:**

- `idx_acopio_ubicacion`: INDEX (`estado, provincia, distrito`).
- `PRIMARY`: PK (`id`).

## recepciones_donacion

Motor: InnoDB. Intercalación: utf8mb4_unicode_ci.

| Campo | Tipo real | Admite NULL | Claves | Valor predeterminado / extra |
|---|---|---|---|---|
| `id` | `int` | No | PK | Sin valor explícito / NULL si es nullable; auto_increment |
| `donacion_id` | `int` | No | FK UQ | Sin valor explícito / NULL si es nullable |
| `receptor_id` | `int` | No | FK | Sin valor explícito / NULL si es nullable |
| `cantidad_declarada` | `decimal(12,2)` | No |  | Sin valor explícito / NULL si es nullable |
| `cantidad_recibida` | `decimal(12,2)` | No |  | Sin valor explícito / NULL si es nullable |
| `unidad` | `varchar(30)` | No |  | Sin valor explícito / NULL si es nullable |
| `constancia` | `varchar(150)` | No |  | Sin valor explícito / NULL si es nullable |
| `observaciones` | `varchar(1000)` | No |  | Sin valor explícito / NULL si es nullable |
| `resultado` | `enum('TOTAL','PARCIAL')` | No |  | Sin valor explícito / NULL si es nullable |
| `fecha` | `datetime` | No |  | CURRENT_TIMESTAMP; DEFAULT_GENERATED |

**Índices y claves:**

- `donacion_id`: UNIQUE (`donacion_id`).
- `PRIMARY`: PK (`id`).
- `receptor_id`: INDEX (`receptor_id`).

**Claves foráneas:**

- `donacion_id` → `donaciones.id` (`recepciones_donacion_ibfk_1`). ON DELETE NO ACTION; ON UPDATE NO ACTION.
- `receptor_id` → `usuarios.id` (`recepciones_donacion_ibfk_2`). ON DELETE NO ACTION; ON UPDATE NO ACTION.

**CHECK:**

- `recepciones_donacion_chk_1`: `((`cantidad_recibida` > 0) and (`cantidad_recibida` <= `cantidad_declarada`))`.

## rutas_recojo

Motor: InnoDB. Intercalación: utf8mb4_unicode_ci.

| Campo | Tipo real | Admite NULL | Claves | Valor predeterminado / extra |
|---|---|---|---|---|
| `id` | `int` | No | PK | Sin valor explícito / NULL si es nullable; auto_increment |
| `fecha` | `date` | No |  | Sin valor explícito / NULL si es nullable |
| `distrito` | `varchar(100)` | No |  | Sin valor explícito / NULL si es nullable |
| `horario` | `varchar(200)` | No |  | Sin valor explícito / NULL si es nullable |
| `responsable` | `varchar(120)` | No |  | Sin valor explícito / NULL si es nullable |
| `observaciones` | `varchar(1000)` | No |  | Cadena vacía |
| `estado` | `enum('PLANIFICADA','EN_PROCESO','COMPLETADA','CANCELADA')` | No |  | PLANIFICADA |
| `fecha_registro` | `datetime` | No |  | CURRENT_TIMESTAMP; DEFAULT_GENERATED |

**Índices y claves:**

- `idx_ruta_fecha`: INDEX (`fecha, distrito, estado`).
- `PRIMARY`: PK (`id`).

## solicitudes_recojo

Motor: InnoDB. Intercalación: utf8mb4_unicode_ci.

| Campo | Tipo real | Admite NULL | Claves | Valor predeterminado / extra |
|---|---|---|---|---|
| `id` | `int` | No | PK | Sin valor explícito / NULL si es nullable; auto_increment |
| `donacion_id` | `int` | No | FK UQ | Sin valor explícito / NULL si es nullable |
| `direccion` | `varchar(200)` | No |  | Sin valor explícito / NULL si es nullable |
| `provincia` | `varchar(100)` | No |  | Sin valor explícito / NULL si es nullable |
| `distrito` | `varchar(100)` | No |  | Sin valor explícito / NULL si es nullable |
| `zona` | `varchar(80)` | No |  | Sin valor explícito / NULL si es nullable |
| `referencia` | `varchar(250)` | No |  | Sin valor explícito / NULL si es nullable |
| `fecha_preferida` | `date` | No |  | Sin valor explícito / NULL si es nullable |
| `horario_preferido` | `varchar(200)` | No |  | Sin valor explícito / NULL si es nullable |
| `telefono` | `varchar(20)` | No |  | Sin valor explícito / NULL si es nullable |
| `fecha_programada` | `date` | Sí |  | Sin valor explícito / NULL si es nullable |
| `horario_programado` | `varchar(200)` | No |  | Cadena vacía |
| `responsable` | `varchar(120)` | No |  | Cadena vacía |
| `observaciones` | `varchar(1000)` | No |  | Cadena vacía |
| `estado` | `enum('SOLICITADO','PROGRAMADO','RECOGIDO','COMPLETADO','RECHAZADO','CANCELADO','INCUMPLIDO')` | No |  | SOLICITADO |
| `fecha_registro` | `datetime` | No |  | CURRENT_TIMESTAMP; DEFAULT_GENERATED |
| `fecha_actualizacion` | `datetime` | No |  | CURRENT_TIMESTAMP; DEFAULT_GENERATED on update CURRENT_TIMESTAMP |

**Índices y claves:**

- `donacion_id`: UNIQUE (`donacion_id`).
- `idx_recojo_filtros`: INDEX (`estado, distrito, fecha_programada`).
- `PRIMARY`: PK (`id`).

**Claves foráneas:**

- `donacion_id` → `donaciones.id` (`fk_recojo_donacion`). ON DELETE NO ACTION; ON UPDATE NO ACTION.

## usuarios

Motor: InnoDB. Intercalación: utf8mb4_unicode_ci.

| Campo | Tipo real | Admite NULL | Claves | Valor predeterminado / extra |
|---|---|---|---|---|
| `id` | `int` | No | PK | Sin valor explícito / NULL si es nullable; auto_increment |
| `nombre` | `varchar(80)` | No |  | Sin valor explícito / NULL si es nullable |
| `apellido` | `varchar(80)` | No |  | Sin valor explícito / NULL si es nullable |
| `email` | `varchar(150)` | No | UQ | Sin valor explícito / NULL si es nullable |
| `password_hash` | `varchar(255)` | No |  | Sin valor explícito / NULL si es nullable |
| `telefono` | `varchar(20)` | No |  | Cadena vacía |
| `rol` | `enum('ADMIN','DONADOR','COMEDOR')` | No |  | DONADOR |
| `estado` | `enum('ACTIVO','INACTIVO')` | No |  | ACTIVO |
| `fecha_registro` | `datetime` | No |  | CURRENT_TIMESTAMP; DEFAULT_GENERATED |
| `comedor_id` | `int` | Sí | FK | Sin valor explícito / NULL si es nullable |

**Índices y claves:**

- `email`: UNIQUE (`email`).
- `fk_usuario_comedor`: INDEX (`comedor_id`).
- `PRIMARY`: PK (`id`).

**Claves foráneas:**

- `comedor_id` → `comedores.id` (`fk_usuario_comedor`). ON DELETE NO ACTION; ON UPDATE NO ACTION.