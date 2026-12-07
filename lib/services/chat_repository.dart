import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:redsocial/models/chat_conversacion.dart';
import 'package:redsocial/models/mensaje_chat.dart';

class ChatRepositoryException implements Exception {
  const ChatRepositoryException({
    required this.operation,
    required this.firebaseException,
  });

  final String operation;
  final FirebaseException firebaseException;
}

class MensajeEntranteChat {
  const MensajeEntranteChat({
    required this.chatId,
    required this.emisorUid,
    required this.texto,
  });

  final String chatId;
  final String emisorUid;
  final String texto;
}

class ChatRepository {
  const ChatRepository({this.firestore});

  final FirebaseFirestore? firestore;

  FirebaseFirestore get _firestore => firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _chats =>
      _firestore.collection('chats');

  static String idChatDirecto(String uidA, String uidB) {
    if (uidA == uidB) {
      throw ArgumentError('No puedes iniciar un chat contigo mismo.');
    }
    final miembros = [uidA, uidB]..sort();
    return '${base64Url.encode(utf8.encode(miembros[0]))}.'
        '${base64Url.encode(utf8.encode(miembros[1]))}';
  }

  Stream<List<ChatConversacion>> observarConversaciones(String uid) {
    return _chats.where('members', arrayContains: uid).snapshots().map((
      snapshot,
    ) {
      final documentos = snapshot.docs.toList()
        ..sort((a, b) {
          final actualizadoA = a.data()['updatedAt'];
          final actualizadoB = b.data()['updatedAt'];
          if (actualizadoA is Timestamp && actualizadoB is Timestamp) {
            return actualizadoB.compareTo(actualizadoA);
          }
          if (actualizadoA is Timestamp) return -1;
          if (actualizadoB is Timestamp) return 1;
          return 0;
        });
      return documentos
          .map(
            (documento) =>
                ChatConversacion.fromMap(documento.id, uid, documento.data()),
          )
          .toList();
    });
  }

  Stream<List<MensajeChat>> observarMensajes(String chatId) {
    return _chats
        .doc(chatId)
        .collection('mensajes')
        .orderBy('createdAt', descending: true)
        .limit(100)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (documento) =>
                    MensajeChat.fromMap(documento.id, documento.data()),
              )
              .toList()
              .reversed
              .toList(),
        );
  }

  Stream<MensajeEntranteChat> observarMensajesEntrantes(String uid) {
    late final StreamController<MensajeEntranteChat> controller;
    StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? subscription;
    final ultimosMensajes = <String, String>{};
    var inicializado = false;

    controller = StreamController<MensajeEntranteChat>(
      onListen: () {
        subscription = _chats
            .where('members', arrayContains: uid)
            .snapshots()
            .listen((snapshot) async {
              if (!inicializado) {
                for (final documento in snapshot.docs) {
                  ultimosMensajes[documento.id] =
                      documento.data()['lastMessageId'] as String? ?? '';
                }
                inicializado = true;
                return;
              }

              for (final cambio in snapshot.docChanges) {
                final datos = cambio.doc.data();
                if (datos == null) continue;
                final mensajeId = datos['lastMessageId'] as String? ?? '';
                final mensajeAnterior = ultimosMensajes[cambio.doc.id];
                ultimosMensajes[cambio.doc.id] = mensajeId;
                if (mensajeId.isEmpty ||
                    mensajeId == mensajeAnterior ||
                    datos['lastMessageUid'] == uid) {
                  continue;
                }

                try {
                  final mensaje = await cambio.doc.reference
                      .collection('mensajes')
                      .doc(mensajeId)
                      .get();
                  final datosMensaje = mensaje.data();
                  if (datosMensaje == null ||
                      datosMensaje['senderUid'] == uid ||
                      datosMensaje['text'] is! String) {
                    continue;
                  }
                  controller.add(
                    MensajeEntranteChat(
                      chatId: cambio.doc.id,
                      emisorUid: datosMensaje['senderUid'] as String,
                      texto: datosMensaje['text'] as String,
                    ),
                  );
                } on FirebaseException catch (error, stackTrace) {
                  controller.addError(error, stackTrace);
                }
              }
            }, onError: controller.addError);
      },
      onCancel: () => subscription?.cancel(),
    );
    return controller.stream;
  }

  Future<String> abrirChatDirecto(String uid, String otroUid) async {
    final chatId = idChatDirecto(uid, otroUid);
    final referencia = _chats.doc(chatId);

    try {
      await referencia.set({
        'members': ([uid, otroUid]..sort()),
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'lastMessageId': '',
        'lastMessageUid': '',
      });
    } on FirebaseException catch (error) {
      if (error.code != 'permission-denied') rethrow;
      final existente = await _buscarChatExistente(uid, otroUid);
      if (existente != null) return existente;
      throw ChatRepositoryException(
        operation: 'crear la conversación',
        firebaseException: error,
      );
    }

    return chatId;
  }

  Future<String?> _buscarChatExistente(String uid, String otroUid) async {
    final referencia = _chats.doc(idChatDirecto(uid, otroUid));
    final DocumentSnapshot<Map<String, dynamic>> conversacion;
    try {
      conversacion = await referencia.get();
    } on FirebaseException catch (error) {
      throw ChatRepositoryException(
        operation: 'comprobar la conversación existente',
        firebaseException: error,
      );
    }

    if (!conversacion.exists) return null;
    final miembros = conversacion.data()?['members'];
    if (miembros is List &&
        miembros.length == 2 &&
        miembros.contains(uid) &&
        miembros.contains(otroUid)) {
      return conversacion.id;
    }
    return null;
  }

  Future<void> enviarMensaje({
    required String chatId,
    required String emisorUid,
    required String texto,
  }) async {
    final contenido = texto.trim();
    if (contenido.isEmpty || contenido.length > 1000) {
      throw ArgumentError.value(texto, 'texto', 'El mensaje no es válido.');
    }

    final chat = _chats.doc(chatId);
    final mensaje = chat.collection('mensajes').doc();
    await _firestore.runTransaction((transaccion) async {
      final existente = await transaccion.get(chat);
      if (!existente.exists) {
        throw StateError('No existe la conversación.');
      }
      final miembros = existente.data()?['members'];
      if (miembros is! List ||
          miembros.length != 2 ||
          !miembros.contains(emisorUid)) {
        throw StateError('No perteneces a esta conversación.');
      }
      final destinatarioUid = miembros.firstWhere(
        (uid) => uid != emisorUid,
        orElse: () => '',
      );
      if (destinatarioUid is! String || destinatarioUid.isEmpty) {
        throw StateError('No se pudo determinar el destinatario.');
      }

      transaccion.update(chat, {
        'updatedAt': FieldValue.serverTimestamp(),
        'lastMessageId': mensaje.id,
        'lastMessageUid': emisorUid,
      });
      transaccion.set(mensaje, {
        'senderUid': emisorUid,
        'text': contenido,
        'createdAt': FieldValue.serverTimestamp(),
      });
      final notificacion = _firestore
          .collection('notificaciones')
          .doc(destinatarioUid)
          .collection('items')
          .doc();
      transaccion.set(notificacion, {
        'titulo': 'Nuevo mensaje',
        'cuerpo': contenido,
        'chatId': chatId,
        'mensajeId': mensaje.id,
        'emisorUid': emisorUid,
        'leida': false,
        'createdAt': FieldValue.serverTimestamp(),
      });
    });
  }
}
