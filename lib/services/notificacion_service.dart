import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:redsocial/services/chat_repository.dart';

class NotificacionEntrante {
  const NotificacionEntrante({required this.titulo, required this.cuerpo});

  final String titulo;
  final String cuerpo;
}

class NotificacionService {
  NotificacionService({FirebaseMessaging? messaging})
    : _messaging = messaging ?? FirebaseMessaging.instance;

  final FirebaseMessaging _messaging;
  final List<NotificacionEntrante> _notificaciones = [];
  final StreamController<NotificacionEntrante> _entrantes =
      StreamController<NotificacionEntrante>.broadcast();
  StreamSubscription<RemoteMessage>? _suscripcionMensajes;
  StreamSubscription<RemoteMessage>? _suscripcionAperturas;
  bool _iniciado = false;

  static final NotificacionService instance = NotificacionService();

  List<NotificacionEntrante> get notificaciones =>
      List<NotificacionEntrante>.unmodifiable(_notificaciones);
  Stream<NotificacionEntrante> get entrantes => _entrantes.stream;

  Future<void> iniciar() async {
    if (_iniciado) return;
    _iniciado = true;

    _suscripcionMensajes = FirebaseMessaging.onMessage.listen(_registrar);
    _suscripcionAperturas = FirebaseMessaging.onMessageOpenedApp.listen(
      _registrar,
    );
    await _messaging.requestPermission();
    final inicial = await _messaging.getInitialMessage();
    if (inicial != null) _registrar(inicial);
  }

  void _registrar(RemoteMessage mensaje) {
    _registrarNotificacion(
      NotificacionEntrante(
        titulo: mensaje.notification?.title ?? 'Nueva notificación',
        cuerpo:
            mensaje.notification?.body ??
            mensaje.data['body']?.toString() ??
            'Tienes una actualización.',
      ),
    );
  }

  void registrarMensajeChat(MensajeEntranteChat mensaje) {
    _registrarNotificacion(
      NotificacionEntrante(titulo: 'Nuevo mensaje', cuerpo: mensaje.texto),
    );
  }

  void _registrarNotificacion(NotificacionEntrante notificacion) {
    _notificaciones.insert(0, notificacion);
    if (_notificaciones.length > 100) _notificaciones.removeLast();
    _entrantes.add(notificacion);
  }

  Future<void> dispose() async {
    await _suscripcionMensajes?.cancel();
    await _suscripcionAperturas?.cancel();
    await _entrantes.close();
  }
}
