import 'package:redsocial/models/publicacion.dart';

class FeedRepository {
  const FeedRepository();

  List<Publicacion> obtenerPublicaciones() {
    final ahora = DateTime.now();
    return [
      Publicacion(
        id: '1',
        autor: 'Lucía Martínez',
        username: 'lucia.crea',
        texto: 'Las mejores ideas nacen cuando compartimos lo que nos inspira. ¿Qué estás creando hoy?',
        likesCount: 128,
        comentariosCount: 14,
        dioLike: false,
        fecha: ahora.subtract(const Duration(hours: 2)),
      ),
      Publicacion(
        id: '2',
        autor: 'Mateo Rivera',
        username: 'mateo.rivera',
        texto: 'Un pequeño recordatorio: cada paso cuenta, incluso los que parecen lentos.',
        likesCount: 86,
        comentariosCount: 9,
        dioLike: true,
        fecha: ahora.subtract(const Duration(hours: 5)),
      ),
      Publicacion(
        id: '3',
        autor: 'Ana Torres',
        username: 'anatorres',
        texto: 'Hoy conocí personas increíbles en esta comunidad. ¡Qué gusto coincidir por aquí!',
        likesCount: 203,
        comentariosCount: 32,
        dioLike: false,
        fecha: ahora.subtract(const Duration(hours: 8)),
      ),
      Publicacion(
        id: '4',
        autor: 'Diego Luna',
        username: 'diegoluna',
        texto: 'Compartir conocimiento nos hace avanzar a todos. ¿Qué aprendiste esta semana?',
        likesCount: 47,
        comentariosCount: 6,
        dioLike: false,
        fecha: ahora.subtract(const Duration(days: 1)),
      ),
    ];
  }
}
