class PerfilUsuario {

  final String nombre;
  final String nombreUsuario;
  final String sobreMi;
  final String? fotoPath;

  const PerfilUsuario({
    required this.nombre,
    required this.nombreUsuario,
    required this.sobreMi,
    this.fotoPath,
  });

  factory PerfilUsuario.fromMap(Map<String, Object?> map) {
    return PerfilUsuario(
      nombre: map['nombre']! as String,
      nombreUsuario: map['nombre_usuario']! as String,
      sobreMi: map['sobre_mi']! as String,
      fotoPath: map['foto_path'] as String?,
    );
  }

  Map<String, Object?> toMap(String firebaseUid) {
    return {
      'firebase_uid': firebaseUid,
      'nombre': nombre,
      'nombre_usuario': nombreUsuario,
      'sobre_mi': sobreMi,
      'foto_path': fotoPath,
    };
  }

  PerfilUsuario copyWith({
    String? nombre,
    String? nombreUsuario,
    String? sobreMi,
    String? fotoPath,
  }) {
    return PerfilUsuario(
      nombre: nombre ?? this.nombre,
      nombreUsuario: nombreUsuario ?? this.nombreUsuario,
      sobreMi: sobreMi ?? this.sobreMi,
      fotoPath: fotoPath ?? this.fotoPath,
    );
  }
}
