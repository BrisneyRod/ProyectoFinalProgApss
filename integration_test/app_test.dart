import 'package:flutter/material.dart' show Scrollable;
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mars_match/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'real app opens the bundled SQLite catalog and Arenal detail',
    (tester) async {
      app.main();
      await tester.pumpAndSettle();

      expect(find.text('MarsMatch'), findsOneWidget);
      expect(find.text('Datos locales'), findsOneWidget);

      await tester.tap(find.text('Explorar los 6 lugares'));
      await tester.pumpAndSettle();

      // The label appears in both the app bar and the bottom navigation bar.
      expect(find.text('Lugares'), findsNWidgets(2));
      expect(find.text('6 sitios'), findsOneWidget);
      expect(find.text('Arenal del Chimborazo'), findsOneWidget);
      expect(find.text('Cráter Haughton'), findsOneWidget);
      expect(find.text('Desierto de Atacama'), findsOneWidget);
      expect(find.text('Sierra Negra'), findsOneWidget);
      expect(find.text('Valle de la Muerte'), findsOneWidget);
      expect(find.text('Valles Secos de McMurdo'), findsOneWidget);

      await tester.tap(find.text('Arenal del Chimborazo'));
      await tester.pumpAndSettle();

      expect(find.text('Detalle ambiental'), findsOneWidget);
      expect(find.text('Arenal del Chimborazo'), findsOneWidget);
      expect(find.text('Datos ambientales'), findsOneWidget);
      expect(find.text('Periodo consultado'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Fuentes y referencias'),
        300,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('Fuentes y referencias'), findsOneWidget);
      expect(find.text('Monthly and Annual Point API'), findsOneWidget);
    },
  );
}
