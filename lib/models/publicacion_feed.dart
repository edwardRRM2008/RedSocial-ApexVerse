import 'package:cloud_firestore/cloud_firestore.dart';

class PublicacionFeed {
  const PublicacionFeed({
    required this.id,
    required this.autorUid,
    required this.autorNombreUsuario,
    required this.texto,
    required this.createdAt,
  });

  final String id;
  final String autorUid;
  final String? autorNombreUsuario;
  final String texto;
  final DateTime? createdAt;

  factory PublicacionFeed.fromMap(String id, Map<String, dynamic> map) {
    final timestamp = map['createdAt'];
    return PublicacionFeed(
      id: id,
      autorUid: map['autorUid'] as String,
      autorNombreUsuario: map['autorNombreUsuario'] as String?,
      texto: map['texto'] as String,
      createdAt: timestamp is Timestamp ? timestamp.toDate() : null,
    );
  }
}
