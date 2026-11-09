# standard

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
