import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:redsocial/screens/juegos_screen.dart';

void main() {
  testWidgets('partida de 3 en raya detecta ganador y permite reiniciar', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: JuegosScreen())),
    );

    await tester.tap(find.byKey(const Key('casilla_0')));
    await tester.tap(find.byKey(const Key('casilla_3')));
    await tester.tap(find.byKey(const Key('casilla_1')));
    await tester.tap(find.byKey(const Key('casilla_4')));
    await tester.tap(find.byKey(const Key('casilla_2')));
    await tester.pumpAndSettle();

    expect(find.text('¡Gana X!'), findsOneWidget);

    await tester.tap(find.byKey(const Key('reiniciar_juego')));
    await tester.pumpAndSettle();

    expect(find.text('Turno de X'), findsOneWidget);
    expect(find.text('¡Gana X!'), findsNothing);
  });
}
