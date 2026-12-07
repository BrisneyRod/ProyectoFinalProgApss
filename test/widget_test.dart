import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mars_match/main.dart';

void main() {
  testWidgets('shows Inicio and navigates to the six place catalog', (
    tester,
  ) async {
    await tester.pumpWidget(const MarsMatchApp());

    expect(find.text('MarsMatch'), findsOneWidget);
    expect(find.text('Explorar los 6 lugares'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Lugares'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Arenal del Chimborazo'), findsOneWidget);
    expect(find.text('Valles Secos de McMurdo'), findsOneWidget);
  });
}
