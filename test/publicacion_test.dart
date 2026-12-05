import 'package:flutter_test/flutter_test.dart';
import 'package:redsocial/models/publicacion.dart';

void main() {
  test('alternarLike activa el me gusta y sube el contador en uno', () {
    final publicacion = Publicacion(
      id: '1',
      autor: 'Edward',
      username: 'edward',
      texto: 'Publicación de prueba',
      likesCount: 10,
      comentariosCount: 2,
      dioLike: false,
      fecha: DateTime(2026),
    );

    publicacion.alternarLike();
    expect(publicacion.likesCount, 11);
    expect(publicacion.dioLike, isTrue);
  });

  test('alternarLike desactiva el me gusta y regresa el contador a su valor original', () {
    final publicacion = Publicacion(
      id: '1',
      autor: 'Edward',
      username: 'edward',
      texto: 'Publicación de prueba',
      likesCount: 11,
      comentariosCount: 2,
      dioLike: true,
      fecha: DateTime(2026),
    );

    publicacion.alternarLike();
    expect(publicacion.likesCount, 10);
    expect(publicacion.dioLike, isFalse);
  });
}
