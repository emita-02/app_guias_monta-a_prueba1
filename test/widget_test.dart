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
    expect(find.text('Clima'), findsOneWidget);
    expect(find.text('Alertas'), findsOneWidget);
    await tester.tap(find.text('Salir'));
    await tester.pumpAndSettle();

    expect(find.text('Entrar como rescatista'), findsOneWidget);
  });
}
