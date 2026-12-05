import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:redsocial/screens/feed_screen.dart';
import 'package:redsocial/screens/login_screen.dart';
import 'package:redsocial/services/auth_service.dart';

class _FakeAuthService extends AuthService {
  const _FakeAuthService();

  @override
  Future<void> signIn(String email, String password) async {}
}

void main() {
  testWidgets('muestra los dos mensajes de error al enviar el login vacío', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: LoginScreen(authService: _FakeAuthService())),
    );

    await tester.ensureVisible(find.byKey(const Key('login_button')));
    await tester.tap(find.byKey(const Key('login_button')));
    await tester.pumpAndSettle();

    expect(find.text('Ingresa tu correo'), findsOneWidget);
    expect(find.text('Ingresa tu contraseña').hitTestable(), findsOneWidget);
  });

  testWidgets('login válido navega al feed y la pantalla de login desaparece', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: LoginScreen(authService: _FakeAuthService())),
    );

    await tester.enterText(
      find.byKey(const Key('login_email')),
      'edward@correo.com',
    );
    await tester.enterText(find.byKey(const Key('login_password')), '123456');
    await tester.ensureVisible(find.byKey(const Key('login_button')));
    await tester.tap(find.byKey(const Key('login_button')));
    await tester.pumpAndSettle();

    expect(find.byType(FeedScreen), findsOneWidget);
    expect(find.byType(LoginScreen), findsNothing);
  });
}
