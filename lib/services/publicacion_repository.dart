import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:redsocial/models/publicacion_feed.dart';
import 'package:redsocial/services/seguimiento_repository.dart';

class PublicacionRepository {
  const PublicacionRepository({
    this.firestore,
    this.seguimientoRepository = const SeguimientoRepository(),
  });

  final FirebaseFirestore? firestore;
  final SeguimientoRepository seguimientoRepository;

  FirebaseFirestore get _firestore => firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _publicaciones =>
      _firestore.collection('publicaciones');

  Stream<List<PublicacionFeed>> observarFeed(String uid) {
    return _publicaciones
        .where('visiblePara', arrayContains: uid)
        .limit(100)
        .snapshots()
        .map((snapshot) {
          final publicaciones = snapshot.docs
              .map(
                (documento) =>
                    PublicacionFeed.fromMap(documento.id, documento.data()),
              )
              .toList();
          publicaciones.sort((a, b) {
            return (b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0))
                .compareTo(
                  a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0),
                );
          });
          return publicaciones;
        });
  }

  Future<void> publicarTexto({
    required String autorUid,
    required String texto,
  }) async {
    final contenido = texto.trim();
    if (contenido.isEmpty || contenido.length > 2000) {
      throw ArgumentError('El texto debe tener entre 1 y 2000 caracteres.');
    }

    final perfil = await _firestore
        .collection('perfiles_publicos')
        .doc(autorUid)
        .get();
    final nombreUsuario = perfil.data()?['nombreUsuario'];
    if (nombreUsuario is! String || nombreUsuario.trim().isEmpty) {
      throw StateError('No se encontró el nombre de usuario del autor.');
    }

    final seguidos = await seguimientoRepository
        .observarSeguidos(autorUid)
        .first;
    await _publicaciones.add({
      'autorUid': autorUid,
      'autorNombreUsuario': nombreUsuario,
      'texto': contenido,
      'visiblePara': <String>{autorUid, ...seguidos}.toList(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}
