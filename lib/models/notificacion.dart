class Notificacion {
  const Notificacion({
    required this.id,
    required this.titulo,
    required this.cuerpo,
    required this.chatId,
    required this.leida,
  });

  final String id;
  final String titulo;
  final String cuerpo;
  final String chatId;
  final bool leida;

  factory Notificacion.fromMap(String id, Map<String, dynamic> map) {
    return Notificacion(
      id: id,
      titulo: map['titulo'] as String? ?? 'Nuevo mensaje',
      cuerpo: map['cuerpo'] as String? ?? '',
      chatId: map['chatId'] as String? ?? '',
      leida: map['leida'] as bool? ?? false,
    );
  }
}
