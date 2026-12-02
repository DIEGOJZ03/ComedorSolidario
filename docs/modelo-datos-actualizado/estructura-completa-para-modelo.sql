-- MODELO DE ESTRUCTURA, SIN DATOS. Generado con SHOW CREATE TABLE de MySQL.
-- Para abrir como modelo: File > Import > Reverse Engineer MySQL Create Script en Workbench.
-- No es una migración: no ejecutar sobre la base habitual con tablas existentes.
-- No contiene DROP, INSERT, credenciales ni registros personales.

CREATE TABLE `comedores` (
  `id` int NOT NULL AUTO_INCREMENT,
  `nombre` varchar(120) COLLATE utf8mb4_unicode_ci NOT NULL,
  `descripcion` varchar(1500) COLLATE utf8mb4_unicode_ci NOT NULL,
  `direccion` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `zona` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `distrito` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `provincia` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `responsable` varchar(120) COLLATE utf8mb4_unicode_ci NOT NULL,
  `telefono` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `estado` enum('ACTIVO','INACTIVO') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'ACTIVO',
  `fecha_registro` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_ubicacion` (`provincia`,`distrito`,`zona`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `productos` (
  `id` int NOT NULL AUTO_INCREMENT,
  `nombre` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `descripcion` varchar(1000) COLLATE utf8mb4_unicode_ci NOT NULL,
  `unidad` varchar(30) COLLATE utf8mb4_unicode_ci NOT NULL,
  `estado` enum('ACTIVO','INACTIVO') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'ACTIVO',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `puntos_acopio` (
  `id` int NOT NULL AUTO_INCREMENT,
  `nombre` varchar(120) COLLATE utf8mb4_unicode_ci NOT NULL,
  `direccion` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `provincia` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `distrito` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `zona` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `referencia` varchar(250) COLLATE utf8mb4_unicode_ci NOT NULL,
  `horarios` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `responsable` varchar(120) COLLATE utf8mb4_unicode_ci NOT NULL,
  `telefono` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `estado` enum('ACTIVO','INACTIVO') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'ACTIVO',
  `fecha_registro` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_acopio_ubicacion` (`estado`,`provincia`,`distrito`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `rutas_recojo` (
  `id` int NOT NULL AUTO_INCREMENT,
  `fecha` date NOT NULL,
  `distrito` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `horario` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `responsable` varchar(120) COLLATE utf8mb4_unicode_ci NOT NULL,
  `observaciones` varchar(1000) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `estado` enum('PLANIFICADA','EN_PROCESO','COMPLETADA','CANCELADA') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'PLANIFICADA',
  `fecha_registro` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_ruta_fecha` (`fecha`,`distrito`,`estado`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `campanias` (
  `id` int NOT NULL AUTO_INCREMENT,
  `comedor_id` int NOT NULL,
  `nombre` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `descripcion` varchar(1000) COLLATE utf8mb4_unicode_ci NOT NULL,
  `fecha_inicio` date NOT NULL,
  `fecha_fin` date NOT NULL,
  `estado` enum('ACTIVO','INACTIVO') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'ACTIVO',
  PRIMARY KEY (`id`),
  KEY `fk_campania_comedor` (`comedor_id`),
  CONSTRAINT `fk_campania_comedor` FOREIGN KEY (`comedor_id`) REFERENCES `comedores` (`id`),
  CONSTRAINT `chk_campania_fechas` CHECK ((`fecha_fin` >= `fecha_inicio`))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `necesidades` (
  `id` int NOT NULL AUTO_INCREMENT,
  `comedor_id` int NOT NULL,
  `nombre` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `descripcion` varchar(1000) COLLATE utf8mb4_unicode_ci NOT NULL,
  `cantidad_necesaria` decimal(12,2) NOT NULL,
  `unidad` varchar(30) COLLATE utf8mb4_unicode_ci NOT NULL,
  `prioridad` enum('ALTA','MEDIA','BAJA') COLLATE utf8mb4_unicode_ci NOT NULL,
  `estado` enum('ACTIVA','INACTIVA') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'ACTIVA',
  `producto_id` int DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_necesidad_comedor` (`comedor_id`),
  KEY `fk_necesidad_producto` (`producto_id`),
  CONSTRAINT `fk_necesidad_comedor` FOREIGN KEY (`comedor_id`) REFERENCES `comedores` (`id`),
  CONSTRAINT `fk_necesidad_producto` FOREIGN KEY (`producto_id`) REFERENCES `productos` (`id`),
  CONSTRAINT `chk_necesidad_cantidad` CHECK ((`cantidad_necesaria` > 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `usuarios` (
  `id` int NOT NULL AUTO_INCREMENT,
  `nombre` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `apellido` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `email` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `password_hash` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `telefono` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `rol` enum('ADMIN','DONADOR','COMEDOR') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'DONADOR',
  `estado` enum('ACTIVO','INACTIVO') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'ACTIVO',
  `fecha_registro` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `comedor_id` int DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `email` (`email`),
  KEY `fk_usuario_comedor` (`comedor_id`),
  CONSTRAINT `fk_usuario_comedor` FOREIGN KEY (`comedor_id`) REFERENCES `comedores` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `configuracion` (
  `clave` varchar(60) COLLATE utf8mb4_unicode_ci NOT NULL,
  `valor` int NOT NULL,
  `actualizado_por` int DEFAULT NULL,
  `fecha` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`clave`),
  KEY `actualizado_por` (`actualizado_por`),
  CONSTRAINT `configuracion_ibfk_1` FOREIGN KEY (`actualizado_por`) REFERENCES `usuarios` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `donaciones` (
  `id` int NOT NULL AUTO_INCREMENT,
  `donante_id` int NOT NULL,
  `comedor_id` int NOT NULL,
  `tipo` enum('ALIMENTOS','UTENSILIOS','DINERO','OTROS') COLLATE utf8mb4_unicode_ci NOT NULL,
  `cantidad` decimal(12,2) NOT NULL,
  `unidad` varchar(30) COLLATE utf8mb4_unicode_ci NOT NULL,
  `descripcion` varchar(1000) COLLATE utf8mb4_unicode_ci NOT NULL,
  `estado` enum('PENDIENTE','ACEPTADA','ENTREGADA','PROGRAMADA','RECHAZADA','CANCELADA','INCUMPLIDA') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'PENDIENTE',
  `fecha_registro` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `fecha_entrega` datetime DEFAULT NULL,
  `activo` tinyint(1) NOT NULL DEFAULT '1',
  `modalidad` enum('DIRECTA','ACOPIO','RECOJO') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'DIRECTA',
  `punto_acopio_id` int DEFAULT NULL,
  `motivo` varchar(1000) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  PRIMARY KEY (`id`),
  KEY `fk_donacion_comedor` (`comedor_id`),
  KEY `idx_donante_fecha` (`donante_id`,`fecha_registro`),
  KEY `idx_estado` (`estado`),
  KEY `fk_donacion_acopio` (`punto_acopio_id`),
  KEY `idx_donador_cupo` (`donante_id`,`activo`,`estado`),
  CONSTRAINT `fk_donacion_acopio` FOREIGN KEY (`punto_acopio_id`) REFERENCES `puntos_acopio` (`id`),
  CONSTRAINT `fk_donacion_comedor` FOREIGN KEY (`comedor_id`) REFERENCES `comedores` (`id`),
  CONSTRAINT `fk_donacion_usuario` FOREIGN KEY (`donante_id`) REFERENCES `usuarios` (`id`),
  CONSTRAINT `chk_donacion_cantidad` CHECK ((`cantidad` > 0)),
  CONSTRAINT `chk_entrega` CHECK ((((`estado` = _utf8mb4'ENTREGADA') and (`fecha_entrega` is not null)) or ((`estado` <> _utf8mb4'ENTREGADA') and (`fecha_entrega` is null))))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `historial_usuario` (
  `id` int NOT NULL AUTO_INCREMENT,
  `usuario_id` int NOT NULL,
  `administrador_id` int NOT NULL,
  `estado` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `motivo` varchar(1000) COLLATE utf8mb4_unicode_ci NOT NULL,
  `fecha` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `usuario_id` (`usuario_id`),
  KEY `administrador_id` (`administrador_id`),
  CONSTRAINT `historial_usuario_ibfk_1` FOREIGN KEY (`usuario_id`) REFERENCES `usuarios` (`id`),
  CONSTRAINT `historial_usuario_ibfk_2` FOREIGN KEY (`administrador_id`) REFERENCES `usuarios` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `historial_donacion` (
  `id` int NOT NULL AUTO_INCREMENT,
  `donacion_id` int NOT NULL,
  `administrador_id` int NOT NULL,
  `estado` varchar(30) COLLATE utf8mb4_unicode_ci NOT NULL,
  `motivo` varchar(1000) COLLATE utf8mb4_unicode_ci NOT NULL,
  `fecha` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `administrador_id` (`administrador_id`),
  KEY `idx_historial_donacion` (`donacion_id`,`fecha`),
  CONSTRAINT `historial_donacion_ibfk_1` FOREIGN KEY (`donacion_id`) REFERENCES `donaciones` (`id`),
  CONSTRAINT `historial_donacion_ibfk_2` FOREIGN KEY (`administrador_id`) REFERENCES `usuarios` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `incidencias_entrega` (
  `id` int NOT NULL AUTO_INCREMENT,
  `donacion_id` int NOT NULL,
  `reportado_por` int NOT NULL,
  `detalle` varchar(1000) COLLATE utf8mb4_unicode_ci NOT NULL,
  `estado` enum('ABIERTA','RESUELTA') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'ABIERTA',
  `resolucion` varchar(1000) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `resuelto_por` int DEFAULT NULL,
  `fecha` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `fecha_resolucion` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `donacion_id` (`donacion_id`),
  KEY `reportado_por` (`reportado_por`),
  KEY `resuelto_por` (`resuelto_por`),
  CONSTRAINT `incidencias_entrega_ibfk_1` FOREIGN KEY (`donacion_id`) REFERENCES `donaciones` (`id`),
  CONSTRAINT `incidencias_entrega_ibfk_2` FOREIGN KEY (`reportado_por`) REFERENCES `usuarios` (`id`),
  CONSTRAINT `incidencias_entrega_ibfk_3` FOREIGN KEY (`resuelto_por`) REFERENCES `usuarios` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `recepciones_donacion` (
  `id` int NOT NULL AUTO_INCREMENT,
  `donacion_id` int NOT NULL,
  `receptor_id` int NOT NULL,
  `cantidad_declarada` decimal(12,2) NOT NULL,
  `cantidad_recibida` decimal(12,2) NOT NULL,
  `unidad` varchar(30) COLLATE utf8mb4_unicode_ci NOT NULL,
  `constancia` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `observaciones` varchar(1000) COLLATE utf8mb4_unicode_ci NOT NULL,
  `resultado` enum('TOTAL','PARCIAL') COLLATE utf8mb4_unicode_ci NOT NULL,
  `fecha` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `donacion_id` (`donacion_id`),
  KEY `receptor_id` (`receptor_id`),
  CONSTRAINT `recepciones_donacion_ibfk_1` FOREIGN KEY (`donacion_id`) REFERENCES `donaciones` (`id`),
  CONSTRAINT `recepciones_donacion_ibfk_2` FOREIGN KEY (`receptor_id`) REFERENCES `usuarios` (`id`),
  CONSTRAINT `recepciones_donacion_chk_1` CHECK (((`cantidad_recibida` > 0) and (`cantidad_recibida` <= `cantidad_declarada`)))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `solicitudes_recojo` (
  `id` int NOT NULL AUTO_INCREMENT,
  `donacion_id` int NOT NULL,
  `direccion` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `provincia` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `distrito` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `zona` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `referencia` varchar(250) COLLATE utf8mb4_unicode_ci NOT NULL,
  `fecha_preferida` date NOT NULL,
  `horario_preferido` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `telefono` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `fecha_programada` date DEFAULT NULL,
  `horario_programado` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `responsable` varchar(120) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `observaciones` varchar(1000) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `estado` enum('SOLICITADO','PROGRAMADO','RECOGIDO','COMPLETADO','RECHAZADO','CANCELADO','INCUMPLIDO') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'SOLICITADO',
  `fecha_registro` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `fecha_actualizacion` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `donacion_id` (`donacion_id`),
  KEY `idx_recojo_filtros` (`estado`,`distrito`,`fecha_programada`),
  CONSTRAINT `fk_recojo_donacion` FOREIGN KEY (`donacion_id`) REFERENCES `donaciones` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `detalle_ruta_recojo` (
  `ruta_id` int NOT NULL,
  `solicitud_id` int NOT NULL,
  `orden` int NOT NULL,
  `activa` tinyint(1) NOT NULL DEFAULT '1',
  `solicitud_activa` int GENERATED ALWAYS AS ((case when `activa` then `solicitud_id` else NULL end)) STORED,
  `fecha_registro` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`ruta_id`,`solicitud_id`),
  UNIQUE KEY `uq_solicitud_ruta_activa` (`solicitud_activa`),
  KEY `fk_parada_solicitud` (`solicitud_id`),
  CONSTRAINT `fk_parada_ruta` FOREIGN KEY (`ruta_id`) REFERENCES `rutas_recojo` (`id`),
  CONSTRAINT `fk_parada_solicitud` FOREIGN KEY (`solicitud_id`) REFERENCES `solicitudes_recojo` (`id`),
  CONSTRAINT `chk_parada_orden` CHECK ((`orden` > 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;