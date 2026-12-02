# Ejecutar la rama compartida en otro equipo

Rama: `diego/mejoras-comedor-entregas`. Abrir en NetBeans la carpeta que contiene `pom.xml`, `src`, `web` y `database`.

## 1. Descargar la version correcta

Si aun no tienes el proyecto:

```powershell
git clone --branch diego/mejoras-comedor-entregas --single-branch https://github.com/DIEGOJZ03/ComedorSolidario.git
cd ComedorSolidario
```

Si ya tienes una copia, conserva primero tus cambios locales; no uses reset ni borres tu carpeta. Con la copia limpia:

```powershell
git fetch origin
git switch diego/mejoras-comedor-entregas
git pull --ff-only origin diego/mejoras-comedor-entregas
```

Si el pull informa cambios locales o ramas divergentes, conservarlos y coordinar su integracion. No forzar el push ni sobrescribir trabajo del equipo.

## 2. Java, Maven y Tomcat

- **JDK 21 o superior** para compilar y para el Tomcat que ejecuta el WAR. El proyecto genera clases Java 21; no funciona con Java 17 ni con un JRE antiguo.
- **Apache Tomcat 10.1**. El proyecto usa Jakarta Servlet 6.0; Tomcat 9 usa otra API.
- **MySQL** iniciado. La comprobacion de esta entrega utiliza MySQL 8.4.
- Maven integrado en NetBeans o instalado en PATH. `pom.xml` ya fija Spring MVC 6.2.19, JDBC MySQL 8.4.0, compiler-plugin 3.13.0 y war-plugin 3.4.0. No hay que instalar un plugin de donaciones o de DAO en NetBeans.

En PowerShell, desde la raiz del proyecto:

```powershell
.\preparar-equipo.ps1
```

El script revisa Java/Maven y copia la plantilla de conexion solo si no existe el archivo local. No ejecuta SQL, no instala software y no reemplaza credenciales existentes. Si la politica de PowerShell no permite ejecutarlo, pueden realizarse los pasos manuales de abajo sin cambiar esa politica.

En Linux/macOS pueden seguirse los mismos pasos manuales con JDK, Maven, Tomcat y MySQL: copiar la plantilla con `cp src/resources/db.properties.example src/resources/db.properties` solo si aun no existe la configuracion local. En el comando Java de diagnostico, separar las entradas del classpath con `:` en lugar de `;`.

Tambien se puede comprobar manualmente:

```powershell
java --version
javac --version
mvn --version
```

En NetBeans seleccionar el JDK en **Herramientas > Plataformas Java** y **Propiedades del proyecto > Fuentes/Plataforma Java**. Registrar Tomcat en **Servicios > Servidores** y elegirlo en **Propiedades del proyecto > Ejecutar**. Configurar tambien su plataforma Java como JDK 21 o superior. Si el menu cambia segun la version del IDE, verificar los mismos tres puntos: JDK del proyecto, Java de Maven y Java de Tomcat.

## 3. Configurar MySQL de este equipo

Copiar `src/resources/db.properties.example` como `src/resources/db.properties` si aun no existe. Editar el archivo local:

```properties
db.url=jdbc:mysql://localhost:3306/comedor_solidario?sslMode=DISABLED&allowPublicKeyRetrieval=true&connectionTimeZone=America/Lima
db.user=TU_USUARIO_MYSQL
db.password=TU_CONTRASENA_MYSQL
```

Usar el usuario y la contraseña de la conexion MySQL de este equipo, por ejemplo la conexion que funciona en Workbench. El puerto puede ser distinto de 3306. El instalador SQL no crea automaticamente el usuario MySQL `comedor_app`.

`db.properties` es privado de cada equipo y esta excluido de Git. La plantilla no se carga por si sola. Si existen variables `CS_DB_URL`, `CS_DB_USER` o `CS_DB_PASSWORD`, estas tienen prioridad sobre el archivo; revisar que no apunten a otro servidor o a las pruebas 3308. Despues de cambiar el archivo, volver a compilar y desplegar.

## 4. Preparar o actualizar la base manualmente

Usar Workbench y revisar los errores despues de cada archivo. La aplicacion no ejecuta estas migraciones al arrancar.

**Equipo nuevo sin el esquema instalado:**

1. Ejecutar `database/comedor_solidario.sql` una sola vez: incluye los datos ficticios iniciales, productos y campañas.
2. Ejecutar `database/migracion_t3_logistica.sql`.
3. Ejecutar `database/migracion_t3_comedor_entregas.sql`.
4. Ejecutar `database/migracion_t3_responsables.sql` (vinculación de la cuenta responsable con el comedor).

No ejecutar ademas `migracion_rubrica.sql`: esa ampliacion ya viene incluida en el instalador inicial.

**Equipo con una base existente:**

Respaldarla primero y aplicar solo las migraciones que falten. No volver a ejecutar el instalador inicial sobre una base con informacion. Si ya tiene las seis tablas T2, aplicar las tres migraciones T3 que correspondan. Si ya funcionan los paneles COMEDOR y las recepciones, solo falta `migracion_t3_responsables.sql`. Para bases anteriores a T2, revisar primero `migracion_rubrica.sql` con el equipo.

La version completa tiene 15 tablas y `usuarios.rol` admite ADMIN, DONADOR y COMEDOR. Los usuarios de la aplicacion son distintos de los usuarios con los que se conecta a MySQL. El registro publico crea DONADOR; las cuentas COMEDOR las crea un ADMIN y las asigna a un comedor.

En pantalla COMEDOR se llama **Encargado del comedor (acceso exclusivo)**. Para dar acceso adicional a un DONADOR existente, ADMIN selecciona su cuenta en Comedores > Crear/Editar > Responsable. No se cambia su rol ni su contraseña: aparece Gestionar mi comedor junto a sus funciones personales. Ver [RESPONSABLES_COMEDOR.md](RESPONSABLES_COMEDOR.md).

## 5. Compilar y ejecutar el codigo actual

1. Cerrar el despliegue anterior en NetBeans.
2. Abrir el proyecto Maven y dejar que se descarguen sus dependencias.
3. Ejecutar **Limpiar y construir**, comprobar `BUILD SUCCESS`, y despues **Ejecutar (F6)**.
4. Abrir `http://localhost:8080/ComedorSolidario/inicio`, adaptando el puerto al Tomcat local. Recargar con Ctrl+F5.

Desde consola, la compilacion equivalente es:

```powershell
mvn -U clean package
```

El WAR de esa compilacion queda en `target/ComedorSolidario.war`. NetBeans ya se encarga de desplegarlo; no instalar otra copia a la vez en el mismo contexto de Tomcat.

Despues de compilar, comprobar conexion y esquema sin modificar datos:

```powershell
java --class-path "target/classes;target/ComedorSolidario/WEB-INF/lib/*" verificacion/DiagnosticoConexion.java
```

Debe terminar con `ESQUEMA COMPLETO`. Un codigo 1 indica fallo de conexion; un codigo 2 indica tablas, columnas o rol COMEDOR pendientes de migracion. Si Maven solo esta disponible dentro de NetBeans, ejecutar Limpiar y construir desde el IDE antes de este diagnostico.

## 6. WAR publicado en dist

`dist/ComedorSolidario.war` se actualiza con esta revision, contiene las dependencias y se genera desde una copia limpia. No incluye `db.properties` ni credenciales de un desarrollador.

Si se despliega directamente ese WAR, configurar **antes de arrancar Tomcat** las variables `CS_DB_URL`, `CS_DB_USER` y `CS_DB_PASSWORD` con la conexion local. Establecerlas en otra consola no cambia un NetBeans/Tomcat que ya estaba abierto. Para trabajar desde NetBeans es mas sencillo usar el archivo local del paso 3 y compilar el proyecto.

Para regenerar un WAR que se vaya a compartir:

```powershell
mvn clean package -Pcompartir
```

El perfil `compartir` conserva las dependencias y omite la conexion privada del WAR. Maven descargara las dependencias en la primera compilacion; no se versiona la cache personal `.m2`.

## 7. Errores habituales

| Mensaje o sintoma | Comprobacion |
|---|---|
| `release version 21 not supported`, `invalid target release: 21` o errores del lenguaje en DAO | Maven esta usando un JDK antiguo. Revisar el Java de `mvn --version` y las plataformas del proyecto. |
| `UnsupportedClassVersionError` o `class file version 65.0` | Tomcat esta ejecutandose con Java anterior a 21. Cambiar su JDK y reiniciarlo. |
| `package jakarta.servlet... does not exist` o imports Spring/JDBC sin resolver | Abrir como proyecto Maven, recargar sus dependencias y compilar. No agregar JAR manuales ni cambiar Jakarta por javax.servlet. |
| `Could not resolve ...`, `PluginResolutionException` o fallo al descargar un plugin Maven | Revisar acceso a Maven Central, proxy y modo sin conexion de Maven/NetBeans. Ejecutar `mvn -U clean package` y conservar el error exacto si continua. |
| `Access denied for user` | El usuario/contraseña MySQL no corresponde a este equipo o prevalece una variable de entorno. |
| `Unknown database`, `Table ... doesn't exist` o `Unknown column comedor_id/modalidad` | Falta instalar o migrar el esquema; ejecutar el diagnostico y revisar el paso 4. |
| Pantallas de donacion con error 500 | Revisar primero el diagnostico MySQL y la salida de Tomcat. Recompilar y desplegar el WAR actual; no usar un WAR guardado de otra version. |
| Fotos nuevas no aparecen en otro equipo | Las fotos subidas estan fuera del WAR, en la carpeta de datos del usuario de Tomcat; Git solo incluye las fotos del proyecto. Su ausencia no impide ejecutar la aplicacion. |

Si hay otro error, compartir las primeras lineas del error de compilacion o de la excepcion de Tomcat, junto con `mvn --version`. Un listado de archivos rojos del IDE no permite atribuirlo a un plugin concreto.
