import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:redsocial/screens/forgot_password_screen.dart';
import 'package:redsocial/services/auth_service.dart';

class _FakeAuthService extends AuthService {
  String? requestedEmail;

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    requestedEmail = email;
  }
}

void main() {
  testWidgets('envía el enlace al correo válido', (tester) async {
    final authService = _FakeAuthService();

    await tester.pumpWidget(
      MaterialApp(
        home: ForgotPasswordScreen(
          authService: authService,
          initialEmail: 'persona@ejemplo.com',
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('send_reset_email_button')));
    await tester.pumpAndSettle();

    expect(authService.requestedEmail, 'persona@ejemplo.com');
    expect(find.textContaining('Firebase aceptó la solicitud'), findsOneWidget);
  });

  testWidgets('valida el correo antes de llamar a Firebase', (tester) async {
    final authService = _FakeAuthService();

    await tester.pumpWidget(
      MaterialApp(home: ForgotPasswordScreen(authService: authService)),
    );
    await tester.tap(find.byKey(const Key('send_reset_email_button')));
    await tester.pumpAndSettle();

    expect(find.text('Ingresa tu correo'), findsOneWidget);
    expect(authService.requestedEmail, isNull);
  });
}
