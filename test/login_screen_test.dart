import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:redsocial/screens/login_screen.dart';

void main() {
  testWidgets('CP-APP-02: formulario vacío muestra Campo obligatorio', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));

    await tester.ensureVisible(find.byKey(const Key('login_button')));
    await tester.tap(find.byKey(const Key('login_button')));
    await tester.pumpAndSettle();

    expect(find.text('Campo obligatorio'), findsNWidgets(2));
  });
}
