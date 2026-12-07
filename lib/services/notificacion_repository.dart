import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:redsocial/models/notificacion.dart';

class NotificacionRepository {
  const NotificacionRepository({this.firestore});

  final FirebaseFirestore? firestore;

  FirebaseFirestore get _firestore => firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _notificacionesDe(String uid) =>
      _firestore.collection('notificaciones').doc(uid).collection('items');

  Stream<List<Notificacion>> observar(String uid) {
    return _notificacionesDe(uid)
        .orderBy('createdAt', descending: true)
        .limit(100)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (documento) =>
                    Notificacion.fromMap(documento.id, documento.data()),
              )
              .toList(growable: false),
        );
  }

  Stream<int> observarNoLeidas(String uid) {
    return _notificacionesDe(uid)
        .where('leida', isEqualTo: false)
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  Future<void> marcarTodasLeidas(String uid) async {
    final pendientes = await _notificacionesDe(uid)
        .where('leida', isEqualTo: false)
        .get();
    if (pendientes.docs.isEmpty) return;

    final batch = _firestore.batch();
    for (final documento in pendientes.docs) {
      batch.update(documento.reference, {'leida': true});
    }
    await batch.commit();
  }

  Future<void> eliminar(String uid, String notificacionId) {
    return _notificacionesDe(uid).doc(notificacionId).delete();
  }
}
