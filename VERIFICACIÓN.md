# Verificación de aceptación

Las pruebas físicas no se han ejecutado. Los estados de las filas indican
únicamente pruebas realizadas en este entorno; la inspección de código no se
considera una prueba de hardware o de comunicación remota.

| Funcionalidad | Escenario | Como lo probe | Resultado | Evidencia |
|---|---|---|---|---|
| Selección de rol | Los botones muestran los nombres requeridos y abren cada panel. | `flutter test` ejecuta la prueba de navegación con Flutter Test. | Automatizada: pasa; no es prueba en dispositivo. | `test/widget_test.dart` |
| Selección de rol | «Salir» vuelve al inicio y detiene el envío de posiciones. | Prueba widget de navegación sin GPS ni Supabase configurados; cancelación también revisada en el controlador. | Navegación automatizada: pasa. Detención real del GPS: pendiente de Android físico. | `test/widget_test.dart`; `lib/features/hiker/application/hiker_operation_controller.dart` |
| Selección de rol | No hay autenticación, código para copiar ni vinculación manual. | Prueba widget: no aparecen campos/códigos de vinculación; revisión de navegación. | Automatizada: pasa; Supabase remoto no probado. | `test/widget_test.dart`; `lib/features/home/presentation/pages/home_page.dart` |
| Detección de caídas | Mostrar la lectura actual del acelerómetro y distinguir REAL/SIMULADA. | `flutter test` envía una lectura mediante stream simulado y ejecuta el simulador; no ejecuté el sensor real ni la pantalla en hardware. | Etiquetas automatizadas: pasan. Sensor real: pendiente de Android físico. | `test/features/hiker/hiker_operation_controller_test.dart`; `lib/features/hiker/presentation/pages/hiker_home_page.dart` |
| Detección de caídas | Detectar secuencia del sensor real y probar con «Simular caída». | `flutter test` verifica umbrales con lecturas construidas y el datasource con stream simulado. | Lógica automatizada: pasa. Sensor real y flujo completo: pendiente de Android físico. | `test/features/hiker/fall_detector_test.dart`; `test/data/datasources/accelerometer_datasource_test.dart` |
| Detección de caídas | Mostrar 20 segundos y permitir «Estoy bien». | Inspección de implementación; no esperé la cuenta en un dispositivo. | Pendiente de Android físico. | `lib/features/hiker/application/hiker_operation_controller.dart`; `lib/features/hiker/presentation/pages/hiker_home_page.dart` |
| Detección de caídas | Al confirmar, avisar al rescatista y mostrar mensaje del sistema. | No ejecutado contra Supabase ni entre dos dispositivos. | Pendiente de Supabase/Realtime y dos dispositivos. | `lib/features/hiker/application/hiker_operation_controller.dart`; `lib/data/datasources/supabase_datasource.dart` |
| Detección de caídas | Al llegar a cero, guardar posición y mostrar alerta y mensaje del sistema al rescatista. | La lógica del detector se probó en unidad; no probé persistencia ni recepción remota. | Detector: pasa en unidad. GPS, persistencia y aviso remoto: pendientes. | `test/features/hiker/fall_detector_test.dart`; `lib/features/rescuer/application/rescuer_dashboard_controller.dart` |
| Posición en el mapa | Solicitar permiso GPS al andinista. | Las pruebas del datasource usan plataforma simulada; no concedí permiso en hardware. | Automatizada con mock: pasa. Solicitud física: pendiente. | `test/data/datasources/geolocator_datasource_test.dart` |
| Posición en el mapa | Guardar posición real cada 15 segundos. | Revisé el temporizador; no medí cadencia ni guardado en un teléfono. | Pendiente de Android físico y Supabase. | `lib/features/hiker/application/hiker_operation_controller.dart` |
| Posición en el mapa | Actualizar el marcador en tiempo real sin recargar la pantalla. | Inspección de stream y rebuild; no conecté clientes reales. | Pendiente de Realtime y dos dispositivos. | `lib/features/rescuer/application/rescuer_dashboard_controller.dart`; `lib/features/rescuer/presentation/pages/rescuer_home_page.dart` |
| Posición en el mapa | Explicar permiso denegado y mantener abierta la aplicación. | Probé estados de permiso denegado con mock; no probé textos ni ajustes de Android en hardware. | Permisos mock: pasan. Flujo físico: pendiente. | `test/data/datasources/geolocator_datasource_test.dart`; `lib/data/datasources/geolocator_datasource.dart` |
| Clima | Consultar usando la posición actual al abrir el panel o al pulsar «Actualizar». | No ejecutado en el flujo integrado con Supabase; prueba del datasource Open-Meteo usa respuesta simulada. | Pendiente de integración remota. | `test/data/datasources/open_meteo_datasource_test.dart`; `lib/features/rescuer/application/rescuer_dashboard_controller.dart` |
| Clima | Mostrar temperatura y velocidad del viento. | Pruebas automatizadas validan el parseo de ambas medidas; no probé la UI integrada en un dispositivo. | Parseo: pasa en pruebas. UI integrada: pendiente. | `test/data/datasources/open_meteo_datasource_test.dart`; `lib/features/rescuer/presentation/pages/rescuer_home_page.dart` |
| Clima | Mostrar «No se pudo obtener el clima» y «Reintentar» si falla, sin cerrar la app. | Pruebas datasource cubren errores HTTP/conexión; widget test fuerza ausencia de posición/configuración y comprueba el mensaje y que el panel sigue abierto. | Error/UI automatizados: pasan. Falla de red real: pendiente. | `test/data/datasources/open_meteo_datasource_test.dart`; `test/widget_test.dart` |
| Chat | Enviar mensajes entre los dos roles desde dispositivos diferentes. | No ejecutado con Supabase remoto ni dos dispositivos. | Pendiente. | `lib/features/chat/application/session_chat_controller.dart`; `lib/data/datasources/supabase_datasource.dart` |
| Chat | Recibir mensajes en tiempo real sin recargar. | No ejecutado con dos clientes conectados. | Pendiente de Realtime y dos dispositivos. | `lib/features/chat/application/session_chat_controller.dart`; `lib/data/datasources/supabase_datasource.dart` |
| Chat | Recuperar el historial en orden cronológico. | Inspección de orden ascendente en consulta; no validé datos persistentes de un servidor. | Pendiente de Supabase real. | `lib/data/datasources/supabase_datasource.dart`; `lib/features/chat/presentation/widgets/session_chat_panel.dart` |
| Chat | Diferenciar visualmente mensajes del sistema y de los usuarios. | Inspección de los widgets; no hay prueba widget específica. | Pendiente de prueba widget/dispositivo. | `lib/features/chat/presentation/widgets/session_chat_panel.dart` |
| Verificación | `flutter analyze` y `flutter test`. | Ejecutados después de estos cambios. | `flutter analyze`: sin incidencias. `flutter test`: 19 pruebas pasan. | Consola de esta ejecución |

## Pendientes físicos y de entorno

- Probar en Android físico el GPS, permisos denegados, frecuencia de 15 segundos
  y detención al salir del rol.
- Probar acelerómetro real, modo simulado, cuenta regresiva, confirmación y
  alerta en dispositivo.
- Probar ubicación, clima, alertas y chat en dos dispositivos conectados al
  mismo proyecto Supabase con RLS y Realtime configurados.
- No se generaron capturas físicas; `evidencias/` no contiene evidencia de
  hardware.
