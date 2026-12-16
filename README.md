# rescate_montana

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

## Configuración de Supabase

La aplicación lee `SUPABASE_URL` y `SUPABASE_PUBLISHABLE_KEY` mediante
`--dart-define`. Por ejemplo:

```shell
flutter run --dart-define=SUPABASE_URL=https://tu-proyecto.supabase.co --dart-define=SUPABASE_PUBLISHABLE_KEY=tu-clave-publicable
```

Al iniciar, la aplicación inicializa Supabase y comprueba la conexión con una
consulta de lectura a `locations`. Si faltan los valores o falla la consulta,
la aplicación sigue ejecutándose y registra el error en la consola.

## Comprobación manual de Open-Meteo

Para consultar la temperatura y el viento actuales de Quito sin una API key:

```shell
dart run tool/check_open_meteo_quito.dart
```

La prueba muestra los resultados en la consola. Las pruebas automatizadas del
datasource usan una respuesta simulada para no depender de una conexión externa:

```shell
flutter test test/data/datasources/open_meteo_datasource_test.dart
```

## Mapa OpenStreetMap

El widget reutilizable `OpenStreetMapView` recibe una ubicación `LatLng`,
centra el mapa y muestra un marcador en esa coordenada. Usa los mosaicos
públicos de OpenStreetMap y su atribución. El `userAgentPackageName`
(`com.rescate.rescate_montana`) corresponde al `applicationId` de Android.

## Acceso al GPS

`GeolocatorDatasource` solicita permiso al usarse, entrega latitud, longitud y
precisión, y ofrece un stream de actualizaciones cancelable. Para dejar de
recibir actualizaciones (por ejemplo, al salir del rol de andinista), suscríbete
a `locationUpdates`, llama a `startLocationUpdates()` y luego a
`stopLocationUpdates()` al terminar; no se solicita acceso en segundo plano.
Android ya declara los permisos de ubicación precisa y aproximada requeridos.
Las pruebas del datasource usan una plataforma simulada:

```shell
flutter test test/data/datasources/geolocator_datasource_test.dart
```

## Acelerómetro

`AccelerometerDatasource` expone las lecturas X/Y/Z y su magnitud en m/s². La
magnitud incluye la gravedad que reporta el acelerómetro; no aplica un
algoritmo de detección de caídas. Suscríbete a `readings`, inicia con
`startListening()` y cancela con `stopListening()` cuando ya no se necesiten
lecturas. El datasource recibe el stream de sensores como dependencia
reemplazable, sin depender de una fuente simulada.

## Inicio y roles locales

La pantalla de inicio permite navegar con `Navigator.push` a los paneles de
andinista y rescatista. Ambos roles son locales; sus tarjetas son únicamente
preparación visual y no activan GPS, acelerómetro, mapas, clima, chat ni
servicios remotos.
