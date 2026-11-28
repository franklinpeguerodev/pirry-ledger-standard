# standard

## Avisos propios

La campana abre la bandeja y muestra cuántos avisos quedan sin leer. Consultar
la bandeja conserva su estado. «Marcar como leído» y «Marcar todos como leídos»
guardan la lectura en el servidor y actualizan el indicador. Actualizar consulta
nuevos avisos. Las fechas se muestran en hora dominicana.
Franklin debe comprobar la recepción y persistencia con una resolución real
de permiso o transferencia y después de volver a iniciar sesión.

## Estado de anulación

El historial y detalle identifican la última solicitud propia de anulación
por factura, con estado y motivo de rechazo. Desde ese indicador se abren Mis
solicitudes y al regresar se recargan factura y solicitud. Una solicitud
pendiente oculta la acción de volver a pedir anulación. Actualizar permite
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

La cabecera de caja permite consultar la jornada de la sucursal de la sesión.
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
