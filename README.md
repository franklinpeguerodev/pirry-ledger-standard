# standard

La dependencia compartida `pirry_ledger_core` está fijada a la revisión
publicada de Core 1.1.0 (`bc01ea6`). Flutter la resuelve desde Git.

## Compatibilidad con el backend y diseño de caja

El backend retiró el permiso de demostración `ViewSalesSummary` (RF-GP-05).
En Mis solicitudes se pueden consultar las anulaciones y los registros históricos
del resumen aparecen como «Resumen de ventas (retirado)».

En tablet horizontal, Facturar muestra el catálogo y el pedido en paralelo
cuando el área de trabajo tiene al menos 960 píxeles lógicos. En pantallas
más estrechas, el botón inferior muestra el total y abre el borrador para
revisarlo. Cambiar de orientación, abrir Cuenta o consultar Avisos conserva
los productos elegidos. El pedido se envía al confirmar en el borrador.

Para revisar los flujos, agrega un producto en Facturar, gira la tablet y
comprueba que la cantidad y el total se conservan. Abre y cierra Cuenta y
Avisos desde ese borrador. En Cuenta, entra a Mis solicitudes y comprueba
el estado y motivo de las anulaciones, además del gesto de actualización.
Desde Facturas, Deudas y Jornada verifica los estados que devuelve el servidor.

Codex verificó este cambio con `flutter analyze --no-pub` sin incidencias,
`flutter test --no-pub` con 35 pruebas aprobadas y
`flutter build apk --debug --no-pub` con compilación correcta. La prueba de
Mis solicitudes falló al detectar la acción retirada antes del cambio. La
suite verifica el historial, la actualización por gesto, la conservación
del borrador a 800 × 1280 y 1280 × 800 y el cierre de sesión desde Cuenta.
La validación táctil en tablet con el backend real queda pendiente.

## Actualización de datos

Deslizar hacia abajo vuelve a consultar Historial, detalle de factura, Jornada,
Deudas, detalle de deuda, Mis solicitudes, Avisos, Productos y el catálogo de
Facturar. El gesto funciona con listas cortas y vacías y permite recuperar una
consulta fallida. Facturar conserva las cantidades y la opción de delivery.
Cobrar también permite recuperar la consulta de la factura con el gesto.

Después de la confirmación del servidor, emitir, cobrar, recuperar un cobro,
editar productos, anular, marcar como no entregada, dejar a deuda y abonar
actualizan las vistas relacionadas de Historial, detalle, Jornada y Deudas.
Cerrar o reabrir Jornada también avisa a esas vistas. Marcar avisos como leídos
actualiza la campana y la bandeja.

Para verificarlo, abrir Jornada antes de emitir la primera factura y regresar
después de emitir. Debe aparecer abierta. Registrar una deuda o un abono y
consultar Deudas e Historial para comprobar el saldo y el estado confirmado.
Deslizar con una lista vacía y después de un error de conexión.
Los cambios realizados desde Admin u otra tablet se consultan con el gesto.

Verificación ejecutada por Codex con `flutter analyze --no-pub` y
`flutter test --no-pub` el 27 de noviembre de 2026, con 34 pruebas aprobadas.
La prueba de Jornada falló antes de conectar la actualización automática.
Las pruebas cubren actualización de Jornada tras la señal
de una operación confirmada y el gesto en listas cortas y vacías a 800 × 1280
y 1280 × 800. La comprobación táctil en tablet y los flujos contra el servidor
real quedan pendientes de Franklin.

La barra superior utiliza la marca y la paleta oscura de Admin, con acceso a
notificaciones y Mi cuenta. La navegación inferior reúne Facturar, Facturas,
Deudas y Jornada. Desde 840 píxeles lógicos se muestra una barra lateral.
Los iconos y las transiciones siguen el estilo de Admin y respetan movimiento
reducido. Facturas abre la lista de facturas emitidas.

Avisos y Mi cuenta se abren en diálogos sobre la pantalla actual. Mi cuenta
muestra nombre, correo y rol, y permite cambiar contraseña, consultar Mis
solicitudes y cerrar sesión con la confirmación del borrador. Cerrar cualquiera
de los dos diálogos permite continuar facturando con las cantidades elegidas.
Android utiliza el mismo icono normal, adaptativo y monocromático de Admin.
La cinta DEBUG está desactivada.

Codex verificó esta adaptación el 28 de noviembre de 2026. Ejecutó
`flutter analyze --no-pub` sin incidencias, `flutter test --no-pub` con 34 pruebas
aprobadas y `flutter build apk --debug --no-pub` con compilación correcta.
La prueba de navegación falló contra la barra anterior al buscar Facturas y
pasó después del cambio. Cubre 800 × 1280 y 1280 × 800, conservación del borrador,
movimiento reducido y cancelación del cierre de sesión. Las pruebas existentes
de Avisos comprueban lectura confirmada y conservación del estado ante rechazo.
Quedan pendientes la comparación visual y táctil con Admin en tablet y la
comprobación del icono en el lanzador de Android.

Codex instaló y ejecutó Standard en el Samsung SM G998U con
`flutter run -d <ID_DISPOSITIVO> --debug --no-pub --dart-define=API_BASE_URL=<URL_DEL_BACKEND>`.
La aplicación inició y hot reload respondió correctamente. El APK compilado
sin `API_BASE_URL` sirve como comprobación de compilación; ejecutar la app
requiere pasar esa URL, porque `Env.validate()` la exige al iniciar.

## Mis solicitudes y cambio de contraseña

Desde Mi cuenta, ambas acciones se abren en un diálogo sobre la pantalla
actual. Al cerrar, se puede continuar con el borrador de factura. Mis
solicitudes también abre el diálogo desde los avisos de anulación en Facturas.
La lista muestra el estado y el motivo de rechazo, y se actualiza al deslizar
hacia abajo (RF-GP-01, RF-GP-02).

En Cambiar contraseña, el formulario se puede desplazar con el teclado
abierto. Si el servidor rechaza el cambio, el diálogo muestra el mensaje y
permite corregir los campos. Tras la confirmación, se cierra y muestra
«Contraseña actualizada» (RF-CA-22).

Codex ejecutó `flutter analyze --no-pub` sin incidencias y
`flutter test --no-pub` con 35 pruebas aprobadas el 28 de noviembre de 2026.
La prueba nueva falló primero al buscar el diálogo de Mis solicitudes. Tras
el cambio comprobó el gesto de actualización a 800 × 1280, el formulario con
teclado simulado a 1280 × 800, el rechazo sin cambio de contraseña en el
servidor simulado, la confirmación y el regreso al borrador. Codex también
compiló, instaló y abrió esta versión en el Samsung SM G998U con
`flutter run -d <ID_DISPOSITIVO> --debug --no-pub --dart-define=API_BASE_URL=<URL_DEL_BACKEND>`.
Queda pendiente verificar el flujo en una tablet física contra el servidor real.

## Avisos propios

La campana abre la bandeja y muestra cuántos avisos quedan sin leer. Consultar
la bandeja conserva su estado. «Marcar como leído» y «Marcar todos como leídos»
guardan la lectura en el servidor y actualizan el indicador. Deslizar consulta
nuevos avisos. Las fechas se muestran en hora dominicana.
Franklin debe comprobar la recepción y persistencia con una resolución real
de permiso o transferencia y después de volver a iniciar sesión.

## Recuperar un delivery no entregado

En el historial o detalle de una factura propia no entregada, «Recuperar cobro»
permite cobrar en efectivo o transferencia. Se usa la operación de recuperación
del servidor y se conserva la jornada original. Una transferencia queda
pendiente de verificación. El historial se actualiza tras la confirmación.
Franklin debe verificar el flujo con una factura propia, una ajena y caja cerrada.

## Deudas de la sucursal

El detalle permite abonar en efectivo o transferencia. Se valida un monto
positivo con máximo dos decimales y hasta el saldo. Una transferencia mantiene
el saldo y bloquea nuevos abonos hasta su resolución administrativa. Los abonos
pueden registrarse con la jornada cerrada. El detalle y el historial de facturas
se actualizan después de la confirmación del servidor.

Desde Deudas en la navegación inferior se consultan las pendientes y saldadas de la
sucursal de la sesión, incluidas las de otros emisores. El detalle muestra
deudor, factura, total, saldo y transferencia pendiente. Deslizar hacia abajo
consulta de nuevo el servidor. La verificación con dos cajeros de una misma
sucursal queda a cargo de Franklin al revisar el PR.

## Estado de anulación

El historial y detalle identifican la última solicitud propia de anulación
por factura, con estado y motivo de rechazo. Desde ese indicador se abren Mis
solicitudes y al regresar se recargan factura y solicitud. Una solicitud
pendiente oculta la acción de volver a pedir anulación. Deslizar permite
consultar una resolución administrativa reciente.
Franklin debe solicitar anulación, resolverla desde Admin y comprobar en
Standard que una aprobación muestra la factura anulada y un rechazo conserva
su estado anterior.

## Ayuda de acceso

Desde «¿No puedes entrar?» se puede solicitar recuperación, reenviar la
activación o ingresar un código existente. La recuperación guía desde el correo
hasta la nueva contraseña y permite volver al login conservando el correo.
Los errores conservan los campos para corregirlos. Mientras se envía una
solicitud, se bloquean nuevos envíos y el regreso al paso anterior.

## Jornada en caja

La navegación inferior permite consultar la jornada de la sucursal de la sesión.
La primera factura abre la jornada. Cuando el servidor exige cierre o reapertura,
la app ofrece consultar la jornada y conserva el pedido para volver a emitirlo.
La reapertura requiere confirmación. Un cierre bloqueado identifica las facturas
y sus emisores. Un cierre exitoso muestra el resumen guardado por el servidor.

Para revisar el flujo, preparar un pedido e intentar emitir con una jornada que
requiera cierre o reapertura. Entrar a Jornada, resolver la operación y volver a
caja. Comprobar los productos y cantidades antes de emitir. Con dos cajeros de
la misma sucursal, comprobar que las facturas inconclusas del compañero bloquean
el cierre e identifican al emisor.

El tema oscuro toma como referencia Admin. La revisión visual en tablet y la
verificación contra el backend requieren ejecución en dispositivo.

## Fotos del catalogo

Los productos pueden tener una foto. La app no las pide una por una: al abrir
el catalogo se sincroniza con el servidor, que le dice que cambio desde la
ultima vez (ADR 015).

- El servidor es el que dice que foto hay y cual falta. La app solo guarda la
  `revision` que le dio y la manda como cursor.
- Las fotos se descargan de una URL firmada que caduca a los 15 minutos, sin
  mandarle el token de la sesion a Cloudflare. La app guarda una copia local y
  dibuja esa copia, no la URL.
- La copia se valida con el `sha256` que da el servidor: si no coincide, la
  foto se descarta.
- Si la sincronizacion falla, el catalogo se muestra igual, sin imagenes: la
  foto nunca bloquea la venta.


A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
