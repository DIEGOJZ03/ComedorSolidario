# Archivos de la ampliación COMEDOR y entregas

Se conserva la rama diego/nuevas-mejoras. Inventario actualizado el 2 de diciembre de 2026. No incluye los diagramas/documentos locales anteriores ni los archivos generados por Maven en target.

## Nuevos

- database/migracion_t3_comedor_entregas.sql
- docs/ARCHIVOS_COMEDOR_ENTREGAS.md
- docs/ROL_COMEDOR_Y_ENTREGAS.md
- docs/roles-entregas-t3.puml
- docs/VERIFICACION_COMEDOR_ENTREGAS.txt
- docs/VERIFICACION_PORTAL_COMEDOR.txt
- docs/VERIFICACION_EQUIPO_LIMPIO.md
- docs/EJECUTAR_EN_OTRO_EQUIPO.md
- preparar-equipo.ps1
- dist/LEEME.md
- dist/ComedorSolidario.war.sha256
- src/java/com/comedorsolidario/controller/ConfiguracionServlet.java
- src/java/com/comedorsolidario/controller/EntregaServlet.java
- src/java/com/comedorsolidario/controller/PortalComedorServlet.java
- src/java/com/comedorsolidario/dao/ConfiguracionDAO.java
- src/java/com/comedorsolidario/dao/EntregaDAO.java
- src/java/com/comedorsolidario/service/ResumenEntregasService.java
- src/java/com/comedorsolidario/service/CatalogoNecesidadesService.java
- verificacion/VerificarComedorEntregas.java
- verificacion/VerificarInstalacionLimpia.java
- web/views/admin/configuracion.jsp
- web/views/comedor/dashboard.jsp
- web/views/comedor/necesidades.jsp
- web/views/entregas/listar.jsp
- web/WEB-INF/tags/crearPassword.tag
- web/assets/js/usuarios.js

## Modificados

- docs/EJECUCION_Y_PRUEBAS_MANUALES_T3.md
- docs/T3_LOGISTICA.md
- src/java/com/comedorsolidario/controller/AdminDonacionServlet.java
- src/java/com/comedorsolidario/controller/AdminUsuarioServlet.java
- src/java/com/comedorsolidario/controller/DonacionServlet.java
- src/java/com/comedorsolidario/controller/LoginServlet.java
- src/java/com/comedorsolidario/controller/RegistroServlet.java
- src/java/com/comedorsolidario/controller/logistica/LogisticaController.java
- src/java/com/comedorsolidario/dao/DonacionDAO.java
- src/java/com/comedorsolidario/dao/LogisticaDAO.java
- src/java/com/comedorsolidario/dao/NecesidadDAO.java
- src/java/com/comedorsolidario/dao/ProductoDAO.java
- src/java/com/comedorsolidario/dao/UsuarioDAO.java
- src/java/com/comedorsolidario/filter/SeguridadFilter.java
- src/java/com/comedorsolidario/model/Usuario.java
- src/java/com/comedorsolidario/util/ValidacionUtil.java
- web/assets/css/refresh.css
- web/assets/js/main.js
- web/assets/js/logistica.js
- web/views/admin/dashboard.jsp
- web/views/admin/donaciones/detalle.jsp
- web/views/admin/usuarios/detalle.jsp
- web/views/admin/usuarios/formulario.jsp
- web/views/admin/usuarios/listar.jsp
- web/views/common/header.jspf
- web/views/common/footer.jspf
- web/views/auth/registro.jsp
- web/views/donante/dashboard.jsp
- web/views/donante/mis-donaciones.jsp
- web/views/donante/realizar-donacion.jsp
- web/views/logistica/historial.jsp
- web/views/logistica/recojos.jsp

Para compartir en otro equipo se agrego el perfil `compartir` en pom.xml, se actualizo dist/ComedorSolidario.war, se corrigio la plantilla db.properties.example y se amplio verificacion/DiagnosticoConexion.java. README.md enlaza la nueva guia de ejecucion. Se conservaron las credenciales locales de db.properties, nbactions.xml y los datos habituales de MySQL. No se agregaron dependencias Maven. La rama compartida es diego/mejoras-comedor-entregas; main no se modifica.
