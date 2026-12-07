import 'package:cloud_firestore/cloud_firestore.dart';

class MensajeChat {
  const MensajeChat({
    required this.id,
    required this.emisorUid,
    required this.texto,
    required this.creadoEn,
  });

  final String id;
  final String emisorUid;
  final String texto;
  final DateTime creadoEn;

  factory MensajeChat.fromMap(String id, Map<String, dynamic> map) {
    final timestamp = map['createdAt'];
    if (timestamp is! Timestamp ||
        map['senderUid'] is! String ||
        map['text'] is! String) {
      throw const FormatException('El mensaje tiene datos inválidos.');
    }

    return MensajeChat(
      id: id,
      emisorUid: map['senderUid'] as String,
      texto: map['text'] as String,
      creadoEn: timestamp.toDate(),
    );
  }
}
