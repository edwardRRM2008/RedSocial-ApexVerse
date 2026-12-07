import 'package:cloud_firestore/cloud_firestore.dart';

class Comunidad {
  const Comunidad({
    required this.id,
    required this.nombre,
    required this.descripcion,
    required this.categoria,
    required this.creadorUid,
    required this.miembros,
<<<<<<< HEAD
=======
    required this.createdAt,
>>>>>>> feature/communities
  });

  final String id;
  final String nombre;
  final String descripcion;
  final String categoria;
  final String creadorUid;
  final int miembros;
<<<<<<< HEAD

  factory Comunidad.fromMap(String id, Map<String, dynamic> map) {
=======
  final DateTime? createdAt;

  factory Comunidad.fromMap(String id, Map<String, dynamic> map) {
    final timestamp = map['createdAt'];
>>>>>>> feature/communities
    return Comunidad(
      id: id,
      nombre: map['nombre'] as String,
      descripcion: map['descripcion'] as String,
      categoria: map['categoria'] as String,
      creadorUid: map['creadorUid'] as String,
      miembros: (map['miembros'] as num?)?.toInt() ?? 0,
<<<<<<< HEAD
    );
  }
=======
      createdAt: timestamp is Timestamp ? timestamp.toDate() : null,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'nombre': nombre.trim(),
      'descripcion': descripcion.trim(),
      'categoria': categoria.trim(),
      'creadorUid': creadorUid,
      'miembros': miembros,
      'createdAt': createdAt == null
          ? FieldValue.serverTimestamp()
          : Timestamp.fromDate(createdAt!),
    };
  }
>>>>>>> feature/communities
}
