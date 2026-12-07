import 'package:cloud_firestore/cloud_firestore.dart';

class Comunidad {
  const Comunidad({
    required this.id,
    required this.nombre,
    required this.descripcion,
    required this.categoria,
    required this.creadorUid,
    required this.miembros,
  });

  final String id;
  final String nombre;
  final String descripcion;
  final String categoria;
  final String creadorUid;
  final int miembros;

  factory Comunidad.fromMap(String id, Map<String, dynamic> map) {
    return Comunidad(
      id: id,
      nombre: map['nombre'] as String,
      descripcion: map['descripcion'] as String,
      categoria: map['categoria'] as String,
      creadorUid: map['creadorUid'] as String,
      miembros: (map['miembros'] as num?)?.toInt() ?? 0,
    );
  }
}
