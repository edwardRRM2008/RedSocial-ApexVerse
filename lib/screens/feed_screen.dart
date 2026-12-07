import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:redsocial/screens/chats_screen.dart';
import 'package:redsocial/screens/comunidades_screen.dart';
import 'package:redsocial/screens/juegos_screen.dart';
import 'package:redsocial/screens/notificaciones_screen.dart';
import 'package:redsocial/screens/perfil_screen.dart';
import 'package:redsocial/services/chat_repository.dart';
import 'package:redsocial/services/notificacion_service.dart';
import 'package:redsocial/services/notificacion_repository.dart';

class FeedScreen extends StatefulWidget {
  const FeedScreen({
    super.key,
    this.notificacionService,
    this.chatRepository = const ChatRepository(),
    this.notificacionRepository = const NotificacionRepository(),
  });

  final NotificacionService? notificacionService;
  final ChatRepository chatRepository;
  final NotificacionRepository notificacionRepository;

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  int _destinoSeleccionado = 0;
  late final NotificacionService _notificacionService =
      widget.notificacionService ?? NotificacionService.instance;
  StreamSubscription<NotificacionEntrante>? _suscripcionNotificaciones;
  StreamSubscription<MensajeEntranteChat>? _suscripcionMensajesChat;

  @override
  void initState() {
    super.initState();
    _suscripcionNotificaciones = _notificacionService.entrantes.listen(
      _mostrarNotificacionEntrante,
    );
    final uid = Firebase.apps.isEmpty
        ? null
        : FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      _suscripcionMensajesChat = widget.chatRepository
          .observarMensajesEntrantes(uid)
          .listen(
            _notificacionService.registrarMensajeChat,
            onError: (Object error) {
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('No se pudieron supervisar mensajes nuevos.'),
                ),
              );
            },
          );
    }
    _notificacionService.iniciar().catchError((Object error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudieron activar notificaciones.')),
      );
    });
  }

  @override
  void dispose() {
    _suscripcionNotificaciones?.cancel();
    _suscripcionMensajesChat?.cancel();
    super.dispose();
  }

  void _mostrarNotificacionEntrante(NotificacionEntrante notificacion) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${notificacion.titulo}: ${notificacion.cuerpo}'),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _destinoSeleccionado,
        children: [
          _paginaInicio(),
          const ChatsScreen(),
          const ComunidadesScreen(),
          const JuegosScreen(),
          NotificacionesScreen(
            notificacionRepository: widget.notificacionRepository,
            currentUid: _uidActual,
          ),
          const PerfilScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _destinoSeleccionado,
        onDestinationSelected: (index) {
          setState(() => _destinoSeleccionado = index);
        },
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFFFE6D5),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Inicio',
          ),
          NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline_rounded),
            selectedIcon: Icon(Icons.chat_bubble_rounded),
            label: 'Chat',
          ),
          NavigationDestination(
            icon: Icon(Icons.groups_outlined),
            selectedIcon: Icon(Icons.groups_rounded),
            label: 'Comunidad',
          ),
          NavigationDestination(
            icon: Icon(Icons.sports_esports_outlined),
            selectedIcon: Icon(Icons.sports_esports_rounded),
            label: 'Jugar',
          ),
          NavigationDestination(
            icon: _iconoNotificaciones(Icons.notifications_outlined),
            selectedIcon: _iconoNotificaciones(Icons.notifications_rounded),
            label: 'Notificaciones',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }

  String? get _uidActual =>
      Firebase.apps.isEmpty ? null : FirebaseAuth.instance.currentUser?.uid;

  Widget _iconoNotificaciones(IconData icono) {
    final uid = _uidActual;
    if (uid == null) return Icon(icono);
    return StreamBuilder<int>(
      stream: widget.notificacionRepository.observarNoLeidas(uid),
      builder: (context, snapshot) {
        final cantidad = snapshot.data ?? 0;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Icon(icono),
            if (cantidad > 0)
              Positioned(
                right: -9,
                top: -7,
                child: Container(
                  constraints: const BoxConstraints(
                    minWidth: 18,
                    minHeight: 18,
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    cantidad > 99 ? '99+' : '$cantidad',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _paginaInicio() {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 226, 226, 226),
      appBar: AppBar(
        title: Image.asset(
          key: const Key('logo_feed'),
          'assets/images/logo_apexverse.png',
          height: 160,
          width: 180,
          fit: BoxFit.contain,
        ),
        centerTitle: true,
      ),
      body: const Center(
        child: Text('Aún no hay publicaciones.', key: Key('feed_empty_state')),
      ),
    );
  }
}

@Preview(name: 'Feed ApexVerse', group: 'ApexVerse')
Widget feedScreenPreview() => const MaterialApp(home: FeedScreen());
