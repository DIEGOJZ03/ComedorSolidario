-- APLICACIÓN MANUAL: detener Tomcat, hacer respaldo y ejecutar después de las dos migraciones T3 anteriores.
-- Conserva cuentas, contraseñas, roles, donaciones y el texto de responsables históricos.
-- No relaciona personas por coincidencia de nombre. El administrador elige la cuenta desde Comedores > Editar.
USE comedor_solidario;
SET @sql_responsable=IF(EXISTS(SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='comedores' AND COLUMN_NAME='responsable_id'),'SELECT 1','ALTER TABLE comedores ADD COLUMN responsable_id INT NULL');
PREPARE stmt_responsable FROM @sql_responsable; EXECUTE stmt_responsable; DEALLOCATE PREPARE stmt_responsable;
SET @sql_responsable=IF(EXISTS(SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='comedores' AND INDEX_NAME='uq_comedor_responsable'),'SELECT 1','ALTER TABLE comedores ADD UNIQUE KEY uq_comedor_responsable(responsable_id)');
PREPARE stmt_responsable FROM @sql_responsable; EXECUTE stmt_responsable; DEALLOCATE PREPARE stmt_responsable;
SET @sql_responsable=IF(EXISTS(SELECT 1 FROM information_schema.REFERENTIAL_CONSTRAINTS WHERE CONSTRAINT_SCHEMA=DATABASE() AND CONSTRAINT_NAME='fk_comedor_responsable'),'SELECT 1','ALTER TABLE comedores ADD CONSTRAINT fk_comedor_responsable FOREIGN KEY(responsable_id) REFERENCES usuarios(id)');
PREPARE stmt_responsable FROM @sql_responsable; EXECUTE stmt_responsable; DEALLOCATE PREPARE stmt_responsable;
-- Un DONADOR conserva su panel y obtiene Gestión de mi comedor al ser responsable de un comedor activo.
-- Una cuenta COMEDOR conserva su acceso exclusivo al comedor de usuarios.comedor_id.
-- Un responsable principal por comedor y un comedor por responsable. Pueden existir otras cuentas exclusivas del comedor.
