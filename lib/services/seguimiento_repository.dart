import 'package:cloud_firestore/cloud_firestore.dart';

class SeguimientoRepository {
  const SeguimientoRepository({this.firestore});

  final FirebaseFirestore? firestore;

  FirebaseFirestore get _firestore => firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _usuariosDe(
    String coleccion,
    String uid,
  ) {
    return _firestore.collection(coleccion).doc(uid).collection('usuarios');
  }

  Stream<List<String>> observarSeguidores(String uid) {
    return _usuariosDe('seguidores', uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((documento) => documento.id).toList());
  }

  Stream<List<String>> observarSeguidos(String uid) {
    return _usuariosDe('seguidos', uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((documento) => documento.id).toList());
  }

  Stream<bool> observarSiSigue(String uid, String otroUid) {
    return _usuariosDe('seguidos', uid)
        .doc(otroUid)
        .snapshots()
        .map((snapshot) => snapshot.exists);
  }

  Future<void> seguir(String uid, String otroUid) async {
    if (uid == otroUid) {
      throw ArgumentError.value(otroUid, 'otroUid', 'No puedes seguirte a ti mismo.');
    }

    final batch = _firestore.batch();
    batch.set(_usuariosDe('seguidos', uid).doc(otroUid), {
      'uid': otroUid,
      'createdAt': FieldValue.serverTimestamp(),
    });
    batch.set(_usuariosDe('seguidores', otroUid).doc(uid), {
      'uid': uid,
      'createdAt': FieldValue.serverTimestamp(),
    });
    await batch.commit();
  }

  Future<void> dejarDeSeguir(String uid, String otroUid) async {
    if (uid == otroUid) {
      throw ArgumentError.value(otroUid, 'otroUid', 'No puedes dejar de seguirte.');
    }

    final batch = _firestore.batch();
    batch.delete(_usuariosDe('seguidos', uid).doc(otroUid));
    batch.delete(_usuariosDe('seguidores', otroUid).doc(uid));
    await batch.commit();
  }
}
