import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:redsocial/models/notificacion.dart';
import 'package:redsocial/services/notificacion_repository.dart';
import 'package:redsocial/widgets/apex_ui.dart';

class NotificacionesScreen extends StatefulWidget {
  const NotificacionesScreen({
    super.key,
    this.notificacionRepository = const NotificacionRepository(),
    this.currentUid,
  });

  final NotificacionRepository notificacionRepository;
  final String? currentUid;

  @override
  State<NotificacionesScreen> createState() => _NotificacionesScreenState();
}

class _NotificacionesScreenState extends State<NotificacionesScreen> {
  bool _marcandoLeidas = false;

  @override
  Widget build(BuildContext context) {
    final uid =
        widget.currentUid ??
        (Firebase.apps.isEmpty ? null : FirebaseAuth.instance.currentUser?.uid);
    return ApexPage(
      title: 'Notificaciones',
      body: uid == null
          ? const Center(child: Text('Inicia sesión para ver notificaciones.'))
          : StreamBuilder<List<Notificacion>>(
              stream: widget.notificacionRepository.observar(uid),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(
                    child: Text('No se pudieron cargar las notificaciones.'),
                  );
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final notificaciones = snapshot.data!;
                if (notificaciones.isEmpty) {
                  return const Center(
                    key: Key('notifications_empty_state'),
                    child: Text('Aún no tienes notificaciones.'),
                  );
                }
                if (notificaciones.any((notificacion) => !notificacion.leida)) {
                  _marcarComoLeidas(uid);
                }
                return ListView.separated(
                  key: const Key('notifications_list'),
                  padding: const EdgeInsets.all(20),
                  itemCount: notificaciones.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final notificacion = notificaciones[index];
                    return Dismissible(
                      key: Key('notification_${notificacion.id}'),
                      direction: DismissDirection.startToEnd,
                      background: Container(
                        alignment: Alignment.centerLeft,
                        padding: const EdgeInsets.only(left: 24),
                        decoration: BoxDecoration(
                          color: Colors.red.shade600,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Icon(
                          Icons.delete_outline_rounded,
                          color: Colors.white,
                        ),
                      ),
                      onDismissed: (_) async {
                        try {
                          await widget.notificacionRepository.eliminar(
                            uid,
                            notificacion.id,
                          );
                        } on FirebaseException catch (error) {
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'No se pudo borrar la notificación (${error.code}).',
                              ),
                            ),
                          );
                        }
                      },
                      child: ApexCard(
                        margin: EdgeInsets.zero,
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const CircleAvatar(
                            backgroundColor: Color(0xFFFFE6D5),
                            child: Icon(Icons.notifications_active_outlined),
                          ),
                          title: Text(
                            notificacion.titulo,
                            style: const TextStyle(
                              color: apexInk,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          subtitle: Text(notificacion.cuerpo),
                          trailing: const Icon(
                            Icons.swipe_right_alt_rounded,
                            color: apexMuted,
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }

  void _marcarComoLeidas(String uid) {
    if (_marcandoLeidas) return;
    _marcandoLeidas = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        await widget.notificacionRepository.marcarTodasLeidas(uid);
      } on FirebaseException catch (error) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('No se pudieron marcar como leídas (${error.code}).'),
          ),
        );
      } finally {
        _marcandoLeidas = false;
      }
    });
  }
}

@Preview(name: 'Notificaciones ApexVerse', group: 'ApexVerse')
Widget notificacionesScreenPreview() =>
    const MaterialApp(home: Scaffold(body: NotificacionesScreen()));
