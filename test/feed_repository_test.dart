import 'package:flutter_test/flutter_test.dart';
import 'package:redsocial/services/feed_repository.dart';

void main() {
  test('el repositorio del feed devuelve una lista no vacía', () {
    final publicaciones = const FeedRepository().obtenerPublicaciones();

    expect(publicaciones, isNotEmpty);
  });
}
