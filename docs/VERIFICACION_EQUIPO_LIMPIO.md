# Verificacion de la entrega para otro equipo

Fecha: 2 de diciembre de 2026. Rama: `diego/mejoras-comedor-entregas`.

## Problemas encontrados al compartir

- El WAR anterior de `dist` no incluia `PortalComedorServlet`, `EntregaDAO` ni Spring MVC. No correspondia al codigo actual de la rama.
- `db.properties.example` contenia valores de conexion especificos de otro equipo. Se sustituyeron por campos que cada integrante debe completar.
- El verificador escribia un archivo de prueba en una ruta relativa fuera del proyecto. Ahora utiliza `target/verificacion`, que existe tambien en una copia descargada.
- El diagnostico de conexion solo comprobaba T2. Ahora revisa las 15 tablas, las columnas T3 y el rol COMEDOR, sin modificar datos.

No se recibio el mensaje exacto de compilacion del otro equipo. No se atribuye ese error a una version concreta de plugin sin su salida de Maven/NetBeans.

## Compilacion y dependencias

Se creo una copia de los archivos compartidos sin `.git`, sin `target` anterior, sin el WAR viejo y sin `src/resources/db.properties`. Se utilizo un repositorio Maven nuevo, vacio e independiente de la cache habitual.

La copia ejecuto `mvn -U clean package -Pcompartir` y descargo sus plugins/dependencias desde Maven Central. Resultado: **BUILD SUCCESS**.

- Maven comprobado: 3.9.16.
- JDK de la comprobacion: Microsoft Java 25.0.4.1.
- Compilacion del proyecto: `release 21`; clases del WAR con version 65, correspondiente a Java 21.
- Se conservaron las versiones de dependencias y plugins que ya fija `pom.xml`. No se agregaron dependencias ni plugins de NetBeans.
- Se ejecuto `preparar-equipo.ps1` desde la copia: detecto Java/Maven y creo solamente la plantilla local que faltaba.

## Instalacion MySQL y ejecucion de los DAO

Se inicializo otra instancia MySQL 8.4.10, vacia y desechable, escuchando solo en `127.0.0.1:3308`. Se ejecutaron en orden el instalador inicial y las dos migraciones T3. Resultado: **15 tablas** y diagnostico **ESQUEMA COMPLETO**.

La base habitual no se utilizo ni se migro. Los scripts SQL del proyecto siguen siendo de aplicacion manual para cada integrante.

## Pantallas y formularios de donaciones

El WAR de la copia limpia se desplego en una instancia temporal de Apache Tomcat 10.1.60 en `127.0.0.1:18080`, apuntando exclusivamente a la base temporal. El contexto de prueba utiliza ese WAR y no la carpeta de despliegue del proyecto original en NetBeans.

`VerificarComedorEntregas.java http` termino con **179 verificaciones satisfactorias**. Incluye las comprobaciones existentes y pruebas expresas de:

1. Apertura del formulario DONADOR con su catalogo.
2. Registro mediante el formulario, su controlador y el DAO real.
3. Persistencia de la donacion, unidad y estado inicial.
4. Aceptacion por COMEDOR y recepcion con cantidad/constancia.
5. Consulta de la constancia por el DONADOR.
6. Registro de una donacion desde el formulario ADMIN.

No aparecieron errores de compilacion de DAO/interfaces ni errores en esos recorridos de donacion dentro del entorno comprobado.

## WAR actualizado y configuracion privada

Se verifico que el WAR incluye Spring MVC 6.2.19, JDBC MySQL 8.4.0, `EntregaDAO`, las interfaces internas `JdbcDAO.Mapper`/`JdbcDAO.Trabajo` y los JSP de donaciones. Tambien se comprobo que omite `WEB-INF/classes/db.properties` incluso despues de crear una configuracion local en la copia de prueba.

`dist/ComedorSolidario.war` se reemplazo por ese archivo verificado. Su SHA-256, disponible tambien en `dist/ComedorSolidario.war.sha256`, es:

```
cdd57a7decbdd46fe57417c902fbab6705ad515ba1969372e56bb491129395c1
```

Para ejecutarlo en otro equipo siguen siendo necesarios JDK 21 o superior, Tomcat 10.1 y la conexion MySQL de ese equipo. Seguir [EJECUTAR_EN_OTRO_EQUIPO.md](EJECUTAR_EN_OTRO_EQUIPO.md). La comprobacion anterior no sustituye conocer el mensaje exacto si el IDE del compañero continua mostrando errores.
