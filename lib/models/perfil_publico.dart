class PerfilPublico {
  const PerfilPublico({
    required this.uid,
    required this.nombre,
    required this.nombreUsuario,
    required this.sobreMi,
  });

  final String uid;
  final String nombre;
  final String nombreUsuario;
  final String sobreMi;

  factory PerfilPublico.fromMap(String uid, Map<String, dynamic> map) {
    return PerfilPublico(
      uid: uid,
      nombre: map['nombre'] as String,
      nombreUsuario: map['nombreUsuario'] as String,
      sobreMi: map['sobreMi'] as String,
    );
  }

  Map<String, Object?> toMap() {
    final username = nombreUsuario.trim().toLowerCase();
    return {
      'uid': uid,
      'nombre': nombre.trim(),
      'nombreUsuario': username,
      'usernameSearch': username,
      'sobreMi': sobreMi.trim(),
    };
  }
}
