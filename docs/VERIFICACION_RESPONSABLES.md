# Verificación de responsables y acceso combinado

Fecha: 2 de diciembre de 2026. Cambios locales en la rama `diego/mejoras-comedor-entregas`.

## Resultados

| Comprobación | Resultado |
|---|---|
| `mvn clean package` y compilación final `mvn clean package -Pcompartir` | BUILD SUCCESS; 57 fuentes Java, release 21. Se utilizó Maven integrado de NetBeans y JDK 25. |
| `VerificarComedorEntregas http` | 179 comprobaciones satisfactorias de los recorridos existentes. |
| `VerificarResponsables` | 64 comprobaciones satisfactorias de candidatos, asignación, autenticación, permisos, CRUD de necesidades y entregas del acceso combinado. |
| JSP con Jasper de Tomcat 10.1.60 | Verificación final con 0 errores. El comprobador externo usa salida de etiquetas en su classpath; las pantallas también se compilaron y ejecutaron mediante peticiones HTTP reales. |
| Conexión MySQL | Diagnóstico de solo lectura correcto en MySQL 8.4.10, instancia desechable 3308. Esquema final: 15 tablas, 135 columnas y 21 claves foráneas. |
| Comprobación visual en navegador | Barra ADMIN fija con scroll de 998 px y borde superior en 0; desplegable/correo, menú DONADOR completo sin desbordamiento horizontal y acceso al panel del comedor asignado. |
| WAR compartido | Completo y sin `WEB-INF/classes/db.properties`. Incluye las clases nuevas/actualizadas, DAO, JSP y dependencias existentes. SHA-256 en `dist/ComedorSolidario.war.sha256`. |

Total: **243 comprobaciones automatizadas satisfactorias** (179 + 64), además de compilación, diagnóstico y revisión visual. Los resultados completos están en [VERIFICACION_RESPONSABLES.txt](VERIFICACION_RESPONSABLES.txt).

Maven conserva la configuración previa que omite las pruebas Surefire. Las 243 comprobaciones se ejecutaron expresamente con el arnés HTTP/JDBC; no se deduce su resultado del BUILD SUCCESS.

## Escenarios comprobados

- Nuevas cuentas registradas públicamente aparecen al cargar el formulario de responsables; ADMIN está excluido y los POST manipulados tampoco pueden asignarlo.
- Un DONADOR elegido responsable conserva rol, contraseña y funciones personales; una sesión que ya estaba abierta obtiene el acceso al refrescar.
- Las donaciones, incidencias e historial personales no incluyen aportes ajenos. El acceso del comedor muestra únicamente los aportes dirigidos a ese comedor.
- El responsable acepta y recibe donaciones de otra persona con constancia. La interfaz y el DAO impiden confirmar el aporte propio; otro encargado sí lo puede recibir.
- El DONADOR responsable registra, edita, desactiva y elimina una necesidad de prueba sin dependencias mediante los formularios reales. No puede gestionar necesidades o donaciones de otro comedor.
- Encargado del comedor es el nombre visible de COMEDOR. Sus cuentas exclusivas no ven ni acceden a las funciones DONADOR.
- Cambiar o retirar al responsable revoca el acceso de gestión de la sesión anterior y conserva su panel personal.
- Desactivar un comedor bloquea su gestión. Desactivar la cuenta invalida su sesión. Conservar un responsable actual inactivo al editar evita retirar silenciosamente la asignación.
- No se permite asignar una persona a dos comedores ni utilizar una cuenta exclusiva de otro comedor. La relación se valida dentro de la transacción y tiene UNIQUE/FK en MySQL.
- Las migraciones se repiten en la instancia desechable y conservan registros históricos. Se comprueban los ciclos anteriores DIRECTA/ACOPIO/RECOJO, recepción parcial, incidencias, configuración, contraseñas y catálogo.

## Alcance del entorno

MySQL de pruebas: `127.0.0.1:3308`. Tomcat de pruebas: `127.0.0.1:18080`, Apache Tomcat 10.1.60 con JDK 25. Ambos procesos de pruebas se detuvieron al terminar. No se ejecutó ninguna migración ni operación de datos contra la base habitual. No se cambiaron credenciales.

Se utilizó Maven distribuido con NetBeans y se desplegó realmente la aplicación en Tomcat. No se automatizó F6 en el IDE contra la base habitual: antes de esa ejecución el usuario debe aplicar manualmente la nueva migración. Las instrucciones están en [RESPONSABLES_COMEDOR.md](RESPONSABLES_COMEDOR.md) y [EJECUTAR_EN_OTRO_EQUIPO.md](EJECUTAR_EN_OTRO_EQUIPO.md).

## Repetir las pruebas

Usar exclusivamente una instancia desechable MySQL en 3308 y Tomcat en 18080 apuntando al mismo esquema. Los verificadores rechazan otra URL y crean datos ficticios. No apuntarlos al MySQL habitual ni retirar esa guarda.

```powershell
mvn clean package
$env:CS_DB_URL='jdbc:mysql://127.0.0.1:3308/comedor_solidario?sslMode=DISABLED&allowPublicKeyRetrieval=true&connectionTimeZone=America/Lima'
$env:CS_DB_USER='root'
$env:CS_DB_PASSWORD=''
New-Item -ItemType Directory -Force target/verificacion-clases
javac -encoding UTF-8 -cp 'target/classes;target/ComedorSolidario/WEB-INF/lib/*' -d target/verificacion-clases verificacion/VerificarComedorEntregas.java verificacion/VerificarResponsables.java
java -Dstdout.encoding=UTF-8 -Dstderr.encoding=UTF-8 -cp 'target/classes;target/ComedorSolidario/WEB-INF/lib/*;target/verificacion-clases' VerificarComedorEntregas http
java -Dstdout.encoding=UTF-8 -Dstderr.encoding=UTF-8 -cp 'target/classes;target/ComedorSolidario/WEB-INF/lib/*;target/verificacion-clases' VerificarResponsables
```

Iniciar los servidores desechables con las variables anteriores antes de las comprobaciones HTTP. Una instancia nueva requiere el instalador y las tres migraciones T3; `VerificarInstalacionLimpia.java instalar-solo-pruebas` conserva la prohibición de reinstalar un esquema existente y solo permite 3308. La documentación manual de la aplicación nunca pide usar ese instalador de pruebas sobre la base habitual.

## Inventario de esta revisión

Archivos nuevos:

- `database/migracion_t3_responsables.sql`
- `docs/RESPONSABLES_COMEDOR.md`
- `docs/VERIFICACION_RESPONSABLES.md`
- `docs/VERIFICACION_RESPONSABLES.txt`
- `verificacion/VerificarResponsables.java`

Archivos modificados:

- `src/java/com/comedorsolidario/model/Comedor.java`
- `src/java/com/comedorsolidario/model/Usuario.java`
- `src/java/com/comedorsolidario/dao/ComedorDAO.java`
- `src/java/com/comedorsolidario/dao/UsuarioDAO.java`
- `src/java/com/comedorsolidario/dao/EntregaDAO.java`
- `src/java/com/comedorsolidario/controller/AdminComedorServlet.java`
- `src/java/com/comedorsolidario/controller/PortalComedorServlet.java`
- `src/java/com/comedorsolidario/controller/EntregaServlet.java`
- `src/java/com/comedorsolidario/filter/SeguridadFilter.java`
- `web/views/admin/comedores/formulario.jsp`
- `web/views/admin/dashboard.jsp`
- `web/views/admin/usuarios/formulario.jsp`
- `web/views/admin/usuarios/listar.jsp`
- `web/views/admin/usuarios/detalle.jsp`
- `web/views/common/header.jspf`
- `web/views/common/footer.jspf`
- `web/views/entregas/listar.jsp`
- `web/assets/css/refresh.css`
- `web/assets/js/main.js`
- `verificacion/DiagnosticoConexion.java`
- `verificacion/VerificarComedorEntregas.java`
- `verificacion/VerificarInstalacionLimpia.java`
- `README.md`
- `docs/EJECUTAR_EN_OTRO_EQUIPO.md`
- `docs/ROL_COMEDOR_Y_ENTREGAS.md`
- `docs/modelo-datos-actualizado/LEEME.md` (advierte qué relación nueva falta en las imágenes históricas)
- `dist/LEEME.md`
- `dist/ComedorSolidario.war`
- `dist/ComedorSolidario.war.sha256`

No hay nuevas dependencias Maven. El código COMEDOR y las cuentas existentes se conservan. Los esquemas e imágenes anteriores no se regeneraron como si se hubieran extraído otra vez de la base habitual: el nuevo vínculo está documentado y Workbench lo incorporará al repetir Reverse Engineer después de la migración manual.
