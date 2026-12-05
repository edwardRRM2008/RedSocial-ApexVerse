import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:redsocial/screens/login_screen.dart';
import 'package:redsocial/screens/perfil_screen.dart';
import 'package:redsocial/services/auth_service.dart';
import 'package:redsocial/models/perfil_usuario.dart';
import 'package:redsocial/services/perfil_repository.dart';

class _FakeAuthService extends AuthService {
  bool signedOut = false;

  @override
  Future<void> signOut() async {
    signedOut = true;
  }
}

class _FakePerfilRepository extends PerfilRepository {
  PerfilUsuario perfil = const PerfilUsuario(
    nombre: 'Nombre inicial',
    nombreUsuario: 'usuario',
    sobreMi: '',
  );

  @override
  Future<PerfilUsuario> cargarPerfil(
    String firebaseUid, {
    required String nombreInicial,
    required String usuarioInicial,
  }) async {
    return perfil;
  }

  @override
  Future<void> guardarPerfil(String firebaseUid, PerfilUsuario perfil) async {
    this.perfil = perfil;
  }
}

void main() {
  testWidgets('cerrar sesión vuelve al login y limpia la navegación', (
    tester,
  ) async {
    final authService = _FakeAuthService();

    await tester.pumpWidget(
      MaterialApp(
        home: PerfilScreen(
          authService: authService,
          firebaseUid: 'test-user',
          perfilRepository: _FakePerfilRepository(),
        ),
      ),
    );

    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('profile_logout_button')));
    await tester.pumpAndSettle();

    expect(authService.signedOut, isTrue);
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(PerfilScreen), findsNothing);
  });

  testWidgets('edita y persiste los datos locales del perfil', (tester) async {
    final perfilRepository = _FakePerfilRepository();
    tester.view.physicalSize = const Size(800, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: PerfilScreen(
          firebaseUid: 'test-user',
          perfilRepository: perfilRepository,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('profile_edit_button')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('edit_profile_name')),
      'Ana López',
    );
    await tester.enterText(
      find.byKey(const Key('edit_profile_username')),
      'ana_lopez',
    );
    await tester.enterText(
      find.byKey(const Key('edit_profile_about')),
      'Me gustan los videojuegos.',
    );
    await tester.tap(find.byKey(const Key('edit_profile_save')));
    await tester.pumpAndSettle();

    expect(find.text('Ana López'), findsOneWidget);
    expect(find.text('@ana_lopez'), findsOneWidget);
    expect(find.text('Me gustan los videojuegos.'), findsOneWidget);
    expect(perfilRepository.perfil.nombre, 'Ana López');
    expect(perfilRepository.perfil.nombreUsuario, 'ana_lopez');
    expect(perfilRepository.perfil.sobreMi, 'Me gustan los videojuegos.');
  });
}
