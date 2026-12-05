class Publicacion {
  Publicacion({
    required this.id,
    required this.autor,
    required this.username,
    required this.texto,
    required this.likesCount,
    required this.comentariosCount,
    required this.dioLike,
    required this.fecha,
    this.imagen,
  });

  final String id;
  final String autor;
  final String username;
  final String texto;
  final int comentariosCount;
  final DateTime fecha;
  final String? imagen;
  int likesCount;
  bool dioLike;

  void alternarLike() {
    dioLike = !dioLike;
    likesCount += dioLike ? 1 : -1;
  }
}