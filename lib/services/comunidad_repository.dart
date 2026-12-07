import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:redsocial/models/comunidad.dart';
import 'package:redsocial/models/mensaje_chat.dart';

class ComunidadRepository {
  const ComunidadRepository({this.firestore});

  final FirebaseFirestore? firestore;

  FirebaseFirestore get _firestore => firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _comunidades =>
      _firestore.collection('comunidades');

  Stream<List<Comunidad>> observarComunidades() {
    return _comunidades
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (documento) =>
                    Comunidad.fromMap(documento.id, documento.data()),
              )
              .toList(),
        );
  }

  Future<void> crearComunidad({
    required String creadorUid,
    required String nombre,
    required String descripcion,
    required String categoria,
  }) async {
    final nombreLimpio = nombre.trim();
    final descripcionLimpia = descripcion.trim();
    final categoriaLimpia = categoria.trim();
    if (nombreLimpio.isEmpty ||
        nombreLimpio.length > 60 ||
        descripcionLimpia.isEmpty ||
        descripcionLimpia.length > 300 ||
        categoriaLimpia.isEmpty ||
        categoriaLimpia.length > 40) {
      throw ArgumentError('Los datos de la comunidad no son válidos.');
    }

    final referencia = _comunidades.doc();
    await _firestore.runTransaction((transaccion) async {
      transaccion.set(referencia, {
        'nombre': nombreLimpio,
        'descripcion': descripcionLimpia,
        'categoria': categoriaLimpia,
        'creadorUid': creadorUid,
        'miembros': 1,
        'createdAt': FieldValue.serverTimestamp(),
      });
      transaccion.set(referencia.collection('miembros').doc(creadorUid), {
        'uid': creadorUid,
        'createdAt': FieldValue.serverTimestamp(),
      });
    });
  }

  Stream<bool> observarSiEsMiembro(String comunidadId, String uid) {
    return _comunidades
        .doc(comunidadId)
        .collection('miembros')
        .doc(uid)
        .snapshots()
        .map((documento) => documento.exists);
  }

  Stream<List<MensajeChat>> observarMensajes(String comunidadId) {
    return _comunidades
        .doc(comunidadId)
        .collection('mensajes')
        .orderBy('createdAt')
        .limitToLast(100)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (documento) =>
                    MensajeChat.fromMap(documento.id, documento.data()),
              )
              .toList(growable: false),
        );
  }

  Future<void> enviarMensaje({
    required String comunidadId,
    required String emisorUid,
    required String texto,
  }) async {
    final contenido = texto.trim();
    if (contenido.isEmpty || contenido.length > 1000) {
      throw ArgumentError.value(texto, 'texto', 'El mensaje no es válido.');
    }
    await _comunidades.doc(comunidadId).collection('mensajes').add({
      'senderUid': emisorUid,
      'text': contenido,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> unirse(String comunidadId, String uid) async {
    await _firestore.runTransaction((transaccion) async {
      final comunidad = _comunidades.doc(comunidadId);
      final miembro = comunidad.collection('miembros').doc(uid);
      final miembroSnapshot = await transaccion.get(miembro);
      if (miembroSnapshot.exists) return;

      final comunidadSnapshot = await transaccion.get(comunidad);
      final miembros =
          (comunidadSnapshot.data()?['miembros'] as num?)?.toInt() ?? 0;
      transaccion.set(miembro, {
        'uid': uid,
        'createdAt': FieldValue.serverTimestamp(),
      });
      transaccion.update(comunidad, {'miembros': miembros + 1});
    });
  }

  Future<void> abandonar(String comunidadId, String uid) async {
    await _firestore.runTransaction((transaccion) async {
      final comunidad = _comunidades.doc(comunidadId);
      final miembro = comunidad.collection('miembros').doc(uid);
      final miembroSnapshot = await transaccion.get(miembro);
      if (!miembroSnapshot.exists) return;

      final comunidadSnapshot = await transaccion.get(comunidad);
      final miembros =
          (comunidadSnapshot.data()?['miembros'] as num?)?.toInt() ?? 0;
      transaccion.delete(miembro);
      transaccion.update(comunidad, {
        'miembros': (miembros - 1).clamp(0, 2147483647),
      });
    });
  }
}
