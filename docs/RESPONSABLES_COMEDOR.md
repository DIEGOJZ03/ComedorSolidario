# Responsables del comedor y acceso combinado

Actualización: 2 de diciembre de 2026.

## Activar en la base habitual, manualmente

1. Detener Tomcat desde NetBeans y respaldar estructura y datos de `comedor_solidario` en Workbench, Server > Data Export.
2. Conectarse a MySQL Workbench con una cuenta que permita ALTER en el esquema.
3. Abrir File > Open SQL Script y seleccionar `database/migracion_t3_responsables.sql`.
4. Si ya funcionan el rol COMEDOR y las recepciones, las migraciones previas ya están aplicadas. Si no, ejecutar primero `migracion_t3_logistica.sql` y `migracion_t3_comedor_entregas.sql`. No reinstalar la base inicial sobre datos existentes.
5. Ejecutar el nuevo script completo con el rayo de ejecutar todo/selección. Revisar Action Output sin errores. Refrescar Schemas.
6. La tabla `comedores` tendrá `responsable_id`, nullable, UNIQUE y FK a `usuarios.id`. Siguen siendo 15 tablas. El script es repetible y conserva cuentas, contraseñas y datos; no relaciona personas por similitud de nombre.
7. En NetBeans, JDK 21 o superior y Tomcat 10.1: Limpiar y construir y luego Ejecutar (F6). Recargar con Ctrl+F5. No ejecutar esta versión contra el esquema anterior sin aplicar antes la ampliación.

La aplicación no ejecuta migraciones al iniciar. Las pruebas automatizadas solo usan MySQL desechable en 127.0.0.1:3308 y Tomcat de pruebas en 18080. No se modifica la base habitual para probar.

## Seleccionar al responsable

Entrar como ADMIN > Comedores > Crear/Editar. Responsable es un desplegable de cuentas activas DONADOR o Encargado del comedor; ADMIN nunca es candidato. Las nuevas cuentas aparecen al volver a cargar el formulario. Se muestran nombre y correo para distinguir personas con nombres iguales. Debajo se muestra el correo de acceso seleccionado. Nunca se muestra ni se solicita su contraseña.

Un comedor tiene un responsable principal y una persona puede ser responsable principal de un comedor. Si ya está asignada a otro, primero se retira allí. Una cuenta exclusiva solo puede ser responsable del mismo comedor que tiene asignado. Pueden mantenerse otras cuentas exclusivas como encargados del mismo comedor.

Los contactos históricos escritos a mano se conservan y no conceden acceso. Elegir una cuenta es una decisión explícita del administrador. En una edición, Sin acceso de responsable retira el vínculo y conserva el nombre de contacto. Un responsable actual inactivo sigue visible para no retirarlo por accidente; su cuenta inactiva no puede iniciar sesión.

## Dos formas de acceso

| Cuenta | Resultado |
|---|---|
| DONADOR sin comedor responsable | Conserva su panel, aportes, perfil, recojos y seguimiento personales. |
| DONADOR elegido responsable | Mantiene las funciones anteriores y aparece Gestionar mi comedor en la cabecera. Dentro de ese acceso dispone del panel, necesidades, donaciones y recepción del comedor. En su seguimiento personal solo ve sus aportes. |
| Encargado del comedor, creado desde Usuarios | Conserva el código interno COMEDOR y `usuarios.comedor_id`. Entra directamente a su comedor; no tiene funciones de donador. |
| ADMIN | Administra y asigna. No se convierte en receptor final. |

Para asignar la responsabilidad adicional de un donador existente se usa Comedores, sin convertirlo a una cuenta exclusiva ni crear otro correo. Las cuentas exclusivas existentes conservan su rol/asignación histórica. El filtro vuelve a consultar la cuenta y su vínculo en cada petición: retirar o cambiar al responsable elimina el acceso anterior incluso con una sesión abierta. Desactivar el comedor bloquea su gestión y mantiene las funciones de donador.

## Entregas y separación de permisos

El responsable puede evaluar aportes del comedor y registrar la recepción física de donaciones de otra persona. **No puede confirmar su propia donación**, aunque sea responsable. La interfaz explica la restricción, oculta la acción y `EntregaDAO.recepcion` también la rechaza. Otro encargado del comedor debe comprobar y registrar esa recepción.

Se conservan las cantidades, actas, recepción parcial, incidencias, recojo previo y pasos físicos de acopio. Un responsable no recibe permisos ADMIN ni puede gestionar otros comedores. Las consultas del panel personal y del comedor usan ámbitos diferentes para donaciones, historial e incidencias.

## Comprobación manual

1. Registrar una cuenta de prueba como donador. Desde ADMIN, abrir Crear comedor: debe aparecer y no deben aparecer administradores.
2. Elegirla y comprobar el correo mostrado debajo. Guardar y entrar con su mismo correo/contraseña: debe conservar Mi panel y mostrar Gestionar mi comedor.
3. Abrir Gestionar mi comedor: comprobar nombre, necesidades y donaciones de ese comedor. Volver a Mi panel: solo debe mostrar sus aportes personales.
4. Crear una cuenta Encargado del comedor desde Usuarios con su comedor asignado: debe abrir únicamente el panel del comedor y rechazar las rutas de donador.
5. Registrar un aporte desde otra cuenta: el responsable debe poder aceptarlo y recibirlo con cantidad, constancia y observaciones. Probar los pasos de recojo/acopio existentes cuando correspondan.
6. Si el responsable dona a su propio comedor, otro encargado debe registrar la recepción. El responsable no puede confirmarla.
7. Cambiar o retirar al responsable desde ADMIN. Refrescar la sesión anterior: debe perder gestión y conservar el acceso personal.
8. En ADMIN, desplazar la página: la barra verde queda arriba. El cuadro Todos los estados de donaciones vigentes ya no aparece en el panel.

## Archivos principales

- `Comedor.responsableId`, `Usuario.comedorResponsableId`, `Usuario.getComedorGestionId` y `Usuario.getRolVisible`: datos y acceso derivado.
- `ComedorDAO.guardarConResponsable`: valida administrador, cuenta, unicidad y pertenencia; guarda comedor y responsable en una sola transacción.
- `UsuarioDAO`: obtiene cuentas y relación real; lista candidatos sin ADMIN.
- `SeguridadFilter`: actualiza permisos de la sesión desde MySQL en cada petición.
- `EntregaDAO`: consulta con ámbito personal o de gestión y prohíbe recibir el aporte propio.
- `AdminComedorServlet`, `PortalComedorServlet`, `EntregaServlet`: formularios y selección del ámbito de consulta.
- JSP, CSS y `main.js`: desplegable/correo, nombre visible del rol y barras fijas. Sin SQL en las vistas.

No se incorporan nuevas dependencias Maven ni se cambian credenciales. Las constantes y valores históricos `COMEDOR` permanecen en la base y el código; el nombre visible es Encargado del comedor.
