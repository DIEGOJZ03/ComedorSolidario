# WAR actualizado para compartir

Este `ComedorSolidario.war` corresponde a la version con los roles ADMIN, DONADOR y COMEDOR. Incluye Spring MVC, MySQL JDBC, JSTL, los DAO y los JSP de donaciones y recepcion.

Actualizado el 2 de diciembre: incluye responsables vinculados a cuentas, acceso combinado del DONADOR, nombre visible Encargado del comedor y barra fija ADMIN. Requiere aplicar manualmente también `database/migracion_t3_responsables.sql`. Ver [funcionamiento](../docs/RESPONSABLES_COMEDOR.md) y [verificación actual: 243 comprobaciones](../docs/VERIFICACION_RESPONSABLES.md).

- Ejecutar con **JDK 21 o superior y Apache Tomcat 10.1**.
- Instalar o migrar manualmente MySQL siguiendo [EJECUTAR_EN_OTRO_EQUIPO.md](../docs/EJECUTAR_EN_OTRO_EQUIPO.md).
- Configurar `CS_DB_URL`, `CS_DB_USER` y `CS_DB_PASSWORD` en el proceso que inicia Tomcat. El WAR compartido no contiene la conexion privada de otro desarrollador.
- Si se trabaja desde NetBeans, configurar `src/resources/db.properties` y compilar el proyecto; no desplegar este WAR a la vez en el mismo contexto.

Se genera con `mvn clean package -Pcompartir`. El archivo `.sha256` permite verificar que se utiliza la misma compilacion. Las comprobaciones de una copia limpia estan en [VERIFICACION_EQUIPO_LIMPIO.md](../docs/VERIFICACION_EQUIPO_LIMPIO.md).
