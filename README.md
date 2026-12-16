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

Con Supabase configurado, al entrar al rol de andinista,
`GeolocatorDatasource` solicita permiso y obtiene una posición GPS real. La
aplicación la guarda cada 15 segundos
mientras el rol permanece en primer plano; al salir, detiene el temporizador,
el sensor y las suscripciones. No se solicita acceso en segundo plano. Si se
deniega el permiso, la pantalla explica por qué se necesita y permanece
abierta. Android ya declara los permisos de ubicación precisa y aproximada.
Las pruebas del datasource usan una plataforma simulada:

```shell
flutter test test/data/datasources/geolocator_datasource_test.dart
```

## Acelerómetro

`AccelerometerDatasource` expone X/Y/Z y magnitud en m/s². En el rol
andinista, la aplicación muestra la lectura actual y etiqueta su origen como
real o simulado. La detección real utiliza caída libre por debajo de 2 m/s²
durante al menos 300 ms, seguida de impacto de 20 m/s² o más dentro de 2 s. La
cuenta de 20 segundos permite confirmar «Estoy bien» antes de publicar la
alerta. «Simular caída» inyecta lecturas del sensor y conserva la posición del
GPS real; no simula coordenadas.

## Operaciones de rescate

Los roles son locales y no requieren Supabase Auth ni códigos para vincular
dispositivos. Al abrir cada rol, los clientes escuchan los datos compartidos en
las tablas existentes `locations`, `fall_events` y `messages`; por ello, esta
configuración anónima representa un canal global compartido y no distingue
entre varios andinistas. Las políticas RLS deben permitir las operaciones
`SELECT` e `INSERT` con el rol `anon`, y Realtime debe estar habilitado para
esas tablas.

La migración aditiva
[`20261216200000_add_session_id_to_rescue_tables.sql`](supabase/migrations/20261216200000_add_session_id_to_rescue_tables.sql)
se conserva, pero esta implementación ya no usa la columna `session_id` y no
requiere aplicar esa migración.

Inicia la aplicación con la URL y la clave publicable del proyecto:

```shell
flutter run --dart-define=SUPABASE_URL=https://tu-proyecto.supabase.co --dart-define=SUPABASE_PUBLISHABLE_KEY=tu-clave-publicable
```

Al abrir el panel del rescatista, el mapa sigue la última posición recibida en
tiempo real. El clima usa esa posición al abrir el panel y se puede actualizar
manualmente. Las alertas de caída y mensajes del sistema se publican en las
tablas existentes. El historial del chat se carga en orden cronológico y
Realtime entrega los mensajes nuevos sin recargar la pantalla.

**Límite de seguridad:** al no usar autenticación ni una vinculación de
operación, los clientes anónimos con estas políticas comparten las ubicaciones,
alertas y mensajes. RLS con acceso `anon` no proporciona aislamiento entre
dispositivos; no uses datos sensibles en esta configuración de prueba.

Para validar localmente:

```shell
flutter analyze
flutter test
```

Los escenarios realizados y las comprobaciones que todavía requieren Supabase
y dispositivos físicos se registran en [`VERIFICACIÓN.md`](VERIFICACIÓN.md).
