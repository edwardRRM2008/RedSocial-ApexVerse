class AuthValidator {
  const AuthValidator._();

  static String? validarEmail(String? valor) {
    final email = valor?.trim() ?? '';
    if (email.isEmpty) {
      return 'Campo obligatorio';
    }
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      return 'Correo no válido';
    }
    return null;
  }

  static String? validarPassword(String? valor) {
    if (valor == null || valor.isEmpty) {
      return 'Campo obligatorio';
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
