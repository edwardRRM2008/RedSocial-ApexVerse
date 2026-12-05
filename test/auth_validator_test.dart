import 'package:flutter_test/flutter_test.dart';
import 'package:redsocial/services/auth_validator.dart';

void main() {
  test('valida el correo: vacío, sin @ y válido', () {
    expect(AuthValidator.validarEmail(''), 'Ingresa tu correo');
    expect(AuthValidator.validarEmail('correo-sin-arroba'), 'Correo no válido');
    expect(AuthValidator.validarEmail('edward@correo.com'), isNull);
  });

  test('valida la contraseña: vacía, corta y válida', () {
    expect(AuthValidator.validarPassword(''), 'Ingresa tu contraseña');
    expect(AuthValidator.validarPassword('123'), 'Mínimo 6 caracteres');
    expect(AuthValidator.validarPassword('123456'), isNull);
  });

  test('autenticar devuelve verdadero con credenciales válidas', () {
    expect(AuthValidator.autenticar('edward@correo.com', '123456'), isTrue);
  });

  test('autenticar devuelve falso con contraseña corta o correo vacío', () {
    expect(AuthValidator.autenticar('edward@correo.com', '123'), isFalse);
    expect(AuthValidator.autenticar('', '123456'), isFalse);
  });
}
