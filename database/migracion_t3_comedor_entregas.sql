-- Ejecutar MANUALMENTE después de migracion_t3_logistica.sql, con respaldo y aplicación detenida.
-- No borra datos ni crea cuentas/contraseñas. DDL MySQL hace commit implícito.
USE comedor_solidario;
ALTER TABLE usuarios MODIFY rol ENUM('ADMIN','DONADOR','COMEDOR') NOT NULL DEFAULT 'DONADOR';
SET @sql_comedor=IF(EXISTS(SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='usuarios' AND COLUMN_NAME='comedor_id'),'SELECT 1','ALTER TABLE usuarios ADD COLUMN comedor_id INT NULL, ADD CONSTRAINT fk_usuario_comedor FOREIGN KEY(comedor_id) REFERENCES comedores(id)');
PREPARE stmt_comedor FROM @sql_comedor; EXECUTE stmt_comedor; DEALLOCATE PREPARE stmt_comedor;
CREATE TABLE IF NOT EXISTS configuracion (
 clave VARCHAR(60) PRIMARY KEY, valor INT NOT NULL,
 actualizado_por INT NULL, fecha DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
 FOREIGN KEY(actualizado_por) REFERENCES usuarios(id)
) ENGINE=InnoDB;
INSERT IGNORE INTO configuracion(clave,valor) VALUES ('MAX_DONACIONES_ACTIVAS',10),('MAX_DONACIONES_LOTE',5);
CREATE TABLE IF NOT EXISTS recepciones_donacion (
 id INT AUTO_INCREMENT PRIMARY KEY, donacion_id INT NOT NULL UNIQUE,
 receptor_id INT NOT NULL, cantidad_declarada DECIMAL(12,2) NOT NULL,
 cantidad_recibida DECIMAL(12,2) NOT NULL, unidad VARCHAR(30) NOT NULL,
 constancia VARCHAR(150) NOT NULL, observaciones VARCHAR(1000) NOT NULL,
 resultado ENUM('TOTAL','PARCIAL') NOT NULL, fecha DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 FOREIGN KEY(donacion_id) REFERENCES donaciones(id), FOREIGN KEY(receptor_id) REFERENCES usuarios(id),
 CHECK(cantidad_recibida>0 AND cantidad_recibida<=cantidad_declarada)
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS incidencias_entrega (
 id INT AUTO_INCREMENT PRIMARY KEY, donacion_id INT NOT NULL, reportado_por INT NOT NULL,
 detalle VARCHAR(1000) NOT NULL, estado ENUM('ABIERTA','RESUELTA') NOT NULL DEFAULT 'ABIERTA',
 resolucion VARCHAR(1000) NOT NULL DEFAULT '', resuelto_por INT NULL,
 fecha DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, fecha_resolucion DATETIME NULL,
 FOREIGN KEY(donacion_id) REFERENCES donaciones(id), FOREIGN KEY(reportado_por) REFERENCES usuarios(id),
 FOREIGN KEY(resuelto_por) REFERENCES usuarios(id)
) ENGINE=InnoDB;
-- Las entregas históricas se conservan. No se fabrican constancias para entregas anteriores.
-- historial_donacion.administrador_id conserva su nombre histórico; referencia al actor real (ADMIN/COMEDOR/DONADOR).
