import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rescate_montana/main.dart';

void main() {
  testWidgets('andinista can enter and exit the local role', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Rescate\nMontaña'), findsOneWidget);
    expect(find.text('Entrar como andinista'), findsOneWidget);
    await tester.tap(find.text('Entrar como andinista'));
    await tester.pumpAndSettle();

    expect(find.text('Panel andinista'), findsOneWidget);
    expect(find.text('Estado de conexión'), findsOneWidget);
    expect(find.text('Ubicación GPS'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('Simular caída'), findsOneWidget);
    expect(find.textContaining('Configura Supabase'), findsOneWidget);
    expect(find.text('Código para el rescatista'), findsNothing);
    await tester.tap(find.text('Salir'));
    await tester.pumpAndSettle();

    expect(find.text('Entrar como andinista'), findsOneWidget);
  });

  testWidgets('rescatista can enter and exit the local role', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    await tester.ensureVisible(find.text('Entrar como rescatista'));
    await tester.tap(find.text('Entrar como rescatista'));
    await tester.pumpAndSettle();

    expect(find.text('Panel rescatista'), findsOneWidget);
    expect(find.text('Mapa operativo'), findsOneWidget);
    expect(find.text('Clima actual'), findsOneWidget);
    expect(find.text('Actualizar'), findsOneWidget);
    expect(find.text('Alertas'), findsWidgets);
    expect(find.byType(TextField), findsNothing);
    expect(find.text('Vincular operación'), findsNothing);
    await tester.ensureVisible(find.text('Actualizar'));
    await tester.tap(find.text('Actualizar'));
    await tester.pumpAndSettle();
    expect(find.text('No se pudo obtener el clima'), findsOneWidget);
    expect(find.text('Reintentar'), findsOneWidget);
    expect(find.text('Panel rescatista'), findsOneWidget);
    await tester.tap(find.text('Salir'));
    await tester.pumpAndSettle();

    expect(find.text('Entrar como rescatista'), findsOneWidget);
  });
}
