class AuthValidator {
  const AuthValidator._();

  static String? validarEmail(String? valor) {
    final email = valor?.trim() ?? '';
    if (email.isEmpty) {
      return 'Ingresa tu correo';
    }
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      return 'Correo no válido';
    }
    return null;
  }

  static String? validarPassword(String? valor) {
    if (valor == null || valor.isEmpty) {
      return 'Ingresa tu contraseña';
    }
    if (valor.length < 6) {
      return 'Mínimo 6 caracteres';
    }
    return null;
  }

  static bool autenticar(String email, String password) {
    return validarEmail(email) == null && validarPassword(password) == null;
  }
}
