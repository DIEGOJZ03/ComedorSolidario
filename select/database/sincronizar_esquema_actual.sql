-- Script idempotente para dejar la BD comedor_solidario lista para la versión actual.
-- Seguro para ejecutar en un solo bloque:
--   * Si una tabla, columna, índice o clave foránea YA existe, no la modifica ni borra datos.
--   * Si falta, la crea para completar las 15 tablas y columnas requeridas por los DAOs.

CREATE DATABASE IF NOT EXISTS comedor_solidario
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE comedor_solidario;

-- ============================================================================
-- 1. TABLAS BASE Y CATÁLOGOS
-- ============================================================================

CREATE TABLE IF NOT EXISTS comedores (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(120) NOT NULL,
    descripcion VARCHAR(1500) NOT NULL,
    direccion VARCHAR(200) NOT NULL,
    zona VARCHAR(80) NOT NULL,
    distrito VARCHAR(100) NOT NULL,
    provincia VARCHAR(100) NOT NULL,
    responsable VARCHAR(120) NOT NULL,
    responsable_id INT NULL,
    telefono VARCHAR(20) NOT NULL,
    estado ENUM('ACTIVO', 'INACTIVO') NOT NULL DEFAULT 'ACTIVO',
    fecha_registro DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uq_comedor_responsable (responsable_id),
    INDEX idx_ubicacion (provincia, distrito, zona)
) ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS usuarios (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(80) NOT NULL,
    apellido VARCHAR(80) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    telefono VARCHAR(20) NOT NULL DEFAULT '',
    rol ENUM('ADMIN', 'DONADOR', 'COMEDOR') NOT NULL DEFAULT 'DONADOR',
    comedor_id INT NULL,
    estado ENUM('ACTIVO', 'INACTIVO') NOT NULL DEFAULT 'ACTIVO',
    fecha_registro DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_usuario_comedor FOREIGN KEY (comedor_id) REFERENCES comedores (id)
) ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS productos (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    descripcion VARCHAR(1000) NOT NULL,
    unidad VARCHAR(30) NOT NULL,
    estado ENUM('ACTIVO', 'INACTIVO') NOT NULL DEFAULT 'ACTIVO'
) ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS campanias (
    id INT AUTO_INCREMENT PRIMARY KEY,
    comedor_id INT NOT NULL,
    nombre VARCHAR(100) NOT NULL,
    descripcion VARCHAR(1000) NOT NULL,
    fecha_inicio DATE NOT NULL,
    fecha_fin DATE NOT NULL,
    estado ENUM('ACTIVO', 'INACTIVO') NOT NULL DEFAULT 'ACTIVO',
    CONSTRAINT fk_campania_comedor FOREIGN KEY (comedor_id) REFERENCES comedores (id),
    CONSTRAINT chk_campania_fechas CHECK (fecha_fin >= fecha_inicio)
) ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS necesidades (
    id INT AUTO_INCREMENT PRIMARY KEY,
    comedor_id INT NOT NULL,
    producto_id INT NULL,
    nombre VARCHAR(100) NOT NULL,
    descripcion VARCHAR(1000) NOT NULL,
    cantidad_necesaria DECIMAL(12, 2) NOT NULL,
    unidad VARCHAR(30) NOT NULL,
    prioridad ENUM('ALTA', 'MEDIA', 'BAJA') NOT NULL,
    estado ENUM('ACTIVA', 'INACTIVA') NOT NULL DEFAULT 'ACTIVA',
    CONSTRAINT fk_necesidad_comedor FOREIGN KEY (comedor_id) REFERENCES comedores (id),
    CONSTRAINT fk_necesidad_producto FOREIGN KEY (producto_id) REFERENCES productos (id),
    CONSTRAINT chk_necesidad_cantidad CHECK (cantidad_necesaria > 0)
) ENGINE = InnoDB;

-- ============================================================================
-- 2. LOGÍSTICA, DONACIONES Y RECOJOS
-- ============================================================================

CREATE TABLE IF NOT EXISTS puntos_acopio (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(120) NOT NULL,
    direccion VARCHAR(200) NOT NULL,
    provincia VARCHAR(100) NOT NULL,
    distrito VARCHAR(100) NOT NULL,
    zona VARCHAR(80) NOT NULL,
    referencia VARCHAR(250) NOT NULL,
    horarios VARCHAR(200) NOT NULL,
    responsable VARCHAR(120) NOT NULL,
    telefono VARCHAR(20) NOT NULL,
    estado ENUM('ACTIVO', 'INACTIVO') NOT NULL DEFAULT 'ACTIVO',
    fecha_registro DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_acopio_ubicacion (estado, provincia, distrito)
) ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS donaciones (
    id INT AUTO_INCREMENT PRIMARY KEY,
    donante_id INT NOT NULL,
    comedor_id INT NOT NULL,
    tipo ENUM('ALIMENTOS', 'UTENSILIOS', 'DINERO', 'OTROS') NOT NULL,
    cantidad DECIMAL(12, 2) NOT NULL,
    unidad VARCHAR(30) NOT NULL,
    descripcion VARCHAR(1000) NOT NULL,
    estado ENUM('PENDIENTE', 'ACEPTADA', 'ENTREGADA', 'PROGRAMADA', 'RECHAZADA', 'CANCELADA', 'INCUMPLIDA') NOT NULL DEFAULT 'PENDIENTE',
    modalidad ENUM('DIRECTA', 'ACOPIO', 'RECOJO') NOT NULL DEFAULT 'DIRECTA',
    punto_acopio_id INT NULL,
    motivo VARCHAR(1000) NOT NULL DEFAULT '',
    activo BOOLEAN NOT NULL DEFAULT TRUE,
    fecha_registro DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    fecha_entrega DATETIME NULL,
    CONSTRAINT fk_donacion_usuario FOREIGN KEY (donante_id) REFERENCES usuarios (id),
    CONSTRAINT fk_donacion_comedor FOREIGN KEY (comedor_id) REFERENCES comedores (id),
    CONSTRAINT fk_donacion_acopio FOREIGN KEY (punto_acopio_id) REFERENCES puntos_acopio (id),
    CONSTRAINT chk_donacion_cantidad CHECK (cantidad > 0),
    CONSTRAINT chk_entrega CHECK (
        (estado = 'ENTREGADA' AND fecha_entrega IS NOT NULL)
        OR (estado <> 'ENTREGADA' AND fecha_entrega IS NULL)
    ),
    INDEX idx_donante_fecha (donante_id, fecha_registro),
    INDEX idx_estado (estado),
    INDEX idx_donador_cupo (donante_id, activo, estado)
) ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS solicitudes_recojo (
    id INT AUTO_INCREMENT PRIMARY KEY,
    donacion_id INT NOT NULL UNIQUE,
    direccion VARCHAR(200) NOT NULL,
    provincia VARCHAR(100) NOT NULL,
    distrito VARCHAR(100) NOT NULL,
    zona VARCHAR(80) NOT NULL,
    referencia VARCHAR(250) NOT NULL,
    fecha_preferida DATE NOT NULL,
    horario_preferido VARCHAR(200) NOT NULL,
    telefono VARCHAR(20) NOT NULL,
    fecha_programada DATE NULL,
    horario_programado VARCHAR(200) NOT NULL DEFAULT '',
    responsable VARCHAR(120) NOT NULL DEFAULT '',
    observaciones VARCHAR(1000) NOT NULL DEFAULT '',
    estado ENUM('SOLICITADO', 'PROGRAMADO', 'RECOGIDO', 'COMPLETADO', 'RECHAZADO', 'CANCELADO', 'INCUMPLIDO') NOT NULL DEFAULT 'SOLICITADO',
    fecha_registro DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    fecha_actualizacion DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_recojo_donacion FOREIGN KEY (donacion_id) REFERENCES donaciones (id),
    INDEX idx_recojo_filtros (estado, distrito, fecha_programada)
) ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS rutas_recojo (
    id INT AUTO_INCREMENT PRIMARY KEY,
    fecha DATE NOT NULL,
    distrito VARCHAR(100) NOT NULL,
    horario VARCHAR(200) NOT NULL,
    responsable VARCHAR(120) NOT NULL,
    observaciones VARCHAR(1000) NOT NULL DEFAULT '',
    estado ENUM('PLANIFICADA', 'EN_PROCESO', 'COMPLETADA', 'CANCELADA') NOT NULL DEFAULT 'PLANIFICADA',
    fecha_registro DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_ruta_fecha (fecha, distrito, estado)
) ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS detalle_ruta_recojo (
    ruta_id INT NOT NULL,
    solicitud_id INT NOT NULL,
    orden INT NOT NULL,
    activa BOOLEAN NOT NULL DEFAULT TRUE,
    solicitud_activa INT GENERATED ALWAYS AS (CASE WHEN activa THEN solicitud_id ELSE NULL END) STORED,
    fecha_registro DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (ruta_id, solicitud_id),
    UNIQUE KEY uq_solicitud_ruta_activa (solicitud_activa),
    CONSTRAINT fk_parada_ruta FOREIGN KEY (ruta_id) REFERENCES rutas_recojo (id),
    CONSTRAINT fk_parada_solicitud FOREIGN KEY (solicitud_id) REFERENCES solicitudes_recojo (id),
    CONSTRAINT chk_parada_orden CHECK (orden > 0)
) ENGINE = InnoDB;

-- ============================================================================
-- 3. AUDITORÍA, CONFIGURACIÓN Y ENTREGAS DE COMEDOR
-- ============================================================================

CREATE TABLE IF NOT EXISTS historial_donacion (
    id INT AUTO_INCREMENT PRIMARY KEY,
    donacion_id INT NOT NULL,
    administrador_id INT NOT NULL,
    estado VARCHAR(30) NOT NULL,
    motivo VARCHAR(1000) NOT NULL,
    fecha DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (donacion_id) REFERENCES donaciones (id),
    FOREIGN KEY (administrador_id) REFERENCES usuarios (id),
    INDEX idx_historial_donacion (donacion_id, fecha)
) ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS historial_usuario (
    id INT AUTO_INCREMENT PRIMARY KEY,
    usuario_id INT NOT NULL,
    administrador_id INT NOT NULL,
    estado VARCHAR(20) NOT NULL,
    motivo VARCHAR(1000) NOT NULL,
    fecha DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (usuario_id) REFERENCES usuarios (id),
    FOREIGN KEY (administrador_id) REFERENCES usuarios (id)
) ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS configuracion (
    clave VARCHAR(60) PRIMARY KEY,
    valor INT NOT NULL,
    actualizado_por INT NULL,
    fecha DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (actualizado_por) REFERENCES usuarios (id)
) ENGINE = InnoDB;

INSERT IGNORE INTO configuracion (clave, valor) VALUES
    ('MAX_DONACIONES_ACTIVAS', 10),
    ('MAX_DONACIONES_LOTE', 5);

CREATE TABLE IF NOT EXISTS recepciones_donacion (
    id INT AUTO_INCREMENT PRIMARY KEY,
    donacion_id INT NOT NULL UNIQUE,
    receptor_id INT NOT NULL,
    cantidad_declarada DECIMAL(12, 2) NOT NULL,
    cantidad_recibida DECIMAL(12, 2) NOT NULL,
    unidad VARCHAR(30) NOT NULL,
    constancia VARCHAR(150) NOT NULL,
    observaciones VARCHAR(1000) NOT NULL,
    resultado ENUM('TOTAL', 'PARCIAL') NOT NULL,
    fecha DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (donacion_id) REFERENCES donaciones (id),
    FOREIGN KEY (receptor_id) REFERENCES usuarios (id),
    CHECK (cantidad_recibida > 0 AND cantidad_recibida <= cantidad_declarada)
) ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS incidencias_entrega (
    id INT AUTO_INCREMENT PRIMARY KEY,
    donacion_id INT NOT NULL,
    reportado_por INT NOT NULL,
    detalle VARCHAR(1000) NOT NULL,
    estado ENUM('ABIERTA', 'RESUELTA') NOT NULL DEFAULT 'ABIERTA',
    resolucion VARCHAR(1000) NOT NULL DEFAULT '',
    resuelto_por INT NULL,
    fecha DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    fecha_resolucion DATETIME NULL,
    FOREIGN KEY (donacion_id) REFERENCES donaciones (id),
    FOREIGN KEY (reportado_por) REFERENCES usuarios (id),
    FOREIGN KEY (resuelto_por) REFERENCES usuarios (id)
) ENGINE = InnoDB;

-- ============================================================================
-- 4. ACTUALIZACIONES CONDICIONALES PARA TABLAS EXISTENTES DE VERSIONES ANTERIORES
-- ============================================================================

-- 4.1 necesidades.producto_id + FK
SET @sync_sql = IF(
    EXISTS(SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'necesidades' AND COLUMN_NAME = 'producto_id'),
    'SELECT 1',
    'ALTER TABLE necesidades ADD COLUMN producto_id INT NULL'
);
PREPARE sync_stmt FROM @sync_sql; EXECUTE sync_stmt; DEALLOCATE PREPARE sync_stmt;

SET @sync_sql = IF(
    EXISTS(SELECT 1 FROM information_schema.TABLE_CONSTRAINTS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'necesidades' AND CONSTRAINT_NAME = 'fk_necesidad_producto'),
    'SELECT 1',
    'ALTER TABLE necesidades ADD CONSTRAINT fk_necesidad_producto FOREIGN KEY (producto_id) REFERENCES productos (id)'
);
PREPARE sync_stmt FROM @sync_sql; EXECUTE sync_stmt; DEALLOCATE PREPARE sync_stmt;

-- 4.2 donaciones: activo, estado completo, modalidad, punto_acopio_id, motivo, FK e índice
SET @sync_sql = IF(
    EXISTS(SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'donaciones' AND COLUMN_NAME = 'activo'),
    'SELECT 1',
    'ALTER TABLE donaciones ADD COLUMN activo BOOLEAN NOT NULL DEFAULT TRUE'
);
PREPARE sync_stmt FROM @sync_sql; EXECUTE sync_stmt; DEALLOCATE PREPARE sync_stmt;

SET @sync_sql = IF(
    EXISTS(SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'donaciones' AND COLUMN_NAME = 'estado' AND COLUMN_TYPE LIKE '%''INCUMPLIDA''%'),
    'SELECT 1',
    'ALTER TABLE donaciones MODIFY estado ENUM(''PENDIENTE'',''ACEPTADA'',''ENTREGADA'',''PROGRAMADA'',''RECHAZADA'',''CANCELADA'',''INCUMPLIDA'') NOT NULL DEFAULT ''PENDIENTE'''
);
PREPARE sync_stmt FROM @sync_sql; EXECUTE sync_stmt; DEALLOCATE PREPARE sync_stmt;

SET @sync_sql = IF(
    EXISTS(SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'donaciones' AND COLUMN_NAME = 'modalidad'),
    'SELECT 1',
    'ALTER TABLE donaciones ADD COLUMN modalidad ENUM(''DIRECTA'',''ACOPIO'',''RECOJO'') NOT NULL DEFAULT ''DIRECTA'''
);
PREPARE sync_stmt FROM @sync_sql; EXECUTE sync_stmt; DEALLOCATE PREPARE sync_stmt;

SET @sync_sql = IF(
    EXISTS(SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'donaciones' AND COLUMN_NAME = 'punto_acopio_id'),
    'SELECT 1',
    'ALTER TABLE donaciones ADD COLUMN punto_acopio_id INT NULL'
);
PREPARE sync_stmt FROM @sync_sql; EXECUTE sync_stmt; DEALLOCATE PREPARE sync_stmt;

SET @sync_sql = IF(
    EXISTS(SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'donaciones' AND COLUMN_NAME = 'motivo'),
    'SELECT 1',
    'ALTER TABLE donaciones ADD COLUMN motivo VARCHAR(1000) NOT NULL DEFAULT '''''
);
PREPARE sync_stmt FROM @sync_sql; EXECUTE sync_stmt; DEALLOCATE PREPARE sync_stmt;

SET @sync_sql = IF(
    EXISTS(SELECT 1 FROM information_schema.TABLE_CONSTRAINTS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'donaciones' AND CONSTRAINT_NAME = 'fk_donacion_acopio'),
    'SELECT 1',
    'ALTER TABLE donaciones ADD CONSTRAINT fk_donacion_acopio FOREIGN KEY (punto_acopio_id) REFERENCES puntos_acopio (id)'
);
PREPARE sync_stmt FROM @sync_sql; EXECUTE sync_stmt; DEALLOCATE PREPARE sync_stmt;

SET @sync_sql = IF(
    EXISTS(SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'donaciones' AND INDEX_NAME = 'idx_donador_cupo'),
    'SELECT 1',
    'CREATE INDEX idx_donador_cupo ON donaciones (donante_id, activo, estado)'
);
PREPARE sync_stmt FROM @sync_sql; EXECUTE sync_stmt; DEALLOCATE PREPARE sync_stmt;

-- 4.3 usuarios: rol COMEDOR y comedor_id + FK
SET @sync_sql = IF(
    EXISTS(SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'usuarios' AND COLUMN_NAME = 'rol' AND COLUMN_TYPE LIKE '%''COMEDOR''%'),
    'SELECT 1',
    'ALTER TABLE usuarios MODIFY rol ENUM(''ADMIN'',''DONADOR'',''COMEDOR'') NOT NULL DEFAULT ''DONADOR'''
);
PREPARE sync_stmt FROM @sync_sql; EXECUTE sync_stmt; DEALLOCATE PREPARE sync_stmt;

SET @sync_sql = IF(
    EXISTS(SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'usuarios' AND COLUMN_NAME = 'comedor_id'),
    'SELECT 1',
    'ALTER TABLE usuarios ADD COLUMN comedor_id INT NULL'
);
PREPARE sync_stmt FROM @sync_sql; EXECUTE sync_stmt; DEALLOCATE PREPARE sync_stmt;

SET @sync_sql = IF(
    EXISTS(SELECT 1 FROM information_schema.TABLE_CONSTRAINTS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'usuarios' AND CONSTRAINT_NAME = 'fk_usuario_comedor'),
    'SELECT 1',
    'ALTER TABLE usuarios ADD CONSTRAINT fk_usuario_comedor FOREIGN KEY (comedor_id) REFERENCES comedores (id)'
);
PREPARE sync_stmt FROM @sync_sql; EXECUTE sync_stmt; DEALLOCATE PREPARE sync_stmt;

-- 4.4 comedores.responsable_id + UNIQUE + FK (de migracion_t3_responsables.sql)
SET @sync_sql = IF(
    EXISTS(SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'comedores' AND COLUMN_NAME = 'responsable_id'),
    'SELECT 1',
    'ALTER TABLE comedores ADD COLUMN responsable_id INT NULL'
);
PREPARE sync_stmt FROM @sync_sql; EXECUTE sync_stmt; DEALLOCATE PREPARE sync_stmt;

SET @sync_sql = IF(
    EXISTS(SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'comedores' AND INDEX_NAME = 'uq_comedor_responsable'),
    'SELECT 1',
    'ALTER TABLE comedores ADD UNIQUE KEY uq_comedor_responsable (responsable_id)'
);
PREPARE sync_stmt FROM @sync_sql; EXECUTE sync_stmt; DEALLOCATE PREPARE sync_stmt;

SET @sync_sql = IF(
    EXISTS(SELECT 1 FROM information_schema.REFERENTIAL_CONSTRAINTS WHERE CONSTRAINT_SCHEMA = DATABASE() AND CONSTRAINT_NAME = 'fk_comedor_responsable'),
    'SELECT 1',
    'ALTER TABLE comedores ADD CONSTRAINT fk_comedor_responsable FOREIGN KEY (responsable_id) REFERENCES usuarios (id)'
);
PREPARE sync_stmt FROM @sync_sql; EXECUTE sync_stmt; DEALLOCATE PREPARE sync_stmt;

