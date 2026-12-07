class ChatConversacion {
  const ChatConversacion({
    required this.id,
    required this.otroUsuarioUid,
  });

  final String id;
  final String otroUsuarioUid;

  factory ChatConversacion.fromMap(
    String id,
    String currentUid,
    Map<String, dynamic> map,
  ) {
    final miembros = map['members'];
    if (miembros is! List || miembros.length != 2) {
      throw const FormatException('La conversación no tiene miembros válidos.');
    }

    final uids = miembros.whereType<String>().toList();
    if (uids.length != 2 || !uids.contains(currentUid)) {
      throw const FormatException('La conversación no pertenece al usuario.');
    }

    return ChatConversacion(
      id: id,
      otroUsuarioUid: uids.firstWhere((uid) => uid != currentUid),
    );
  }
}
