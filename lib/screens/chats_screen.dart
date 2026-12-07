import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:redsocial/models/chat_conversacion.dart';
import 'package:redsocial/models/mensaje_chat.dart';
import 'package:redsocial/models/perfil_publico.dart';
import 'package:redsocial/screens/buscar_usuarios_screen.dart';
import 'package:redsocial/screens/comunidades_screen.dart';
import 'package:redsocial/services/chat_repository.dart';
import 'package:redsocial/services/perfil_repository.dart';
import 'package:redsocial/services/seguimiento_repository.dart';
import 'package:redsocial/widgets/apex_ui.dart';

class ChatsScreen extends StatefulWidget {
  const ChatsScreen({
    super.key,
    this.currentUid,
    this.chatRepository = const ChatRepository(),
    this.perfilRepository = const PerfilRepository(),
    this.seguimientoRepository = const SeguimientoRepository(),
  });

  final String? currentUid;
  final ChatRepository chatRepository;
  final PerfilRepository perfilRepository;
  final SeguimientoRepository seguimientoRepository;

  @override
  State<ChatsScreen> createState() => _ChatsScreenState();
}

class _ChatsScreenState extends State<ChatsScreen> {
  PerfilPublico? _perfilSeleccionado;
  late String? _currentUid;
  Stream<List<ChatConversacion>>? _conversaciones;

  @override
  void initState() {
    super.initState();
    _currentUid = _obtenerUid();
    _crearStreamConversaciones();
  }

  @override
  void didUpdateWidget(covariant ChatsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    final uid = _obtenerUid();
    if (uid != _currentUid ||
        oldWidget.chatRepository != widget.chatRepository) {
      _currentUid = uid;
      _crearStreamConversaciones();
    }
  }

  String? _obtenerUid() {
    if (widget.currentUid != null) return widget.currentUid;
    if (Firebase.apps.isEmpty) return null;
    return FirebaseAuth.instance.currentUser?.uid;
  }

  void _crearStreamConversaciones() {
    final uid = _currentUid;
    _conversaciones = uid == null
        ? null
        : widget.chatRepository.observarConversaciones(uid);
  }

  Future<void> _abrirBusqueda() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => BuscarUsuariosScreen(
          currentUid: _currentUid,
          chatRepository: widget.chatRepository,
          perfilRepository: widget.perfilRepository,
          seguimientoRepository: widget.seguimientoRepository,
          onOpenChat: _seleccionarConversacion,
        ),
      ),
    );
  }

  Future<void> _abrirComunidades() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => ComunidadesScreen(firebaseUid: _currentUid),
      ),
    );
  }

  Future<void> _seleccionarConversacion(PerfilPublico perfil) async {
    final uid = _currentUid;
    if (uid == null) return;
    try {
      await widget.chatRepository.abrirChatDirecto(uid, perfil.uid);
      if (!mounted) return;
      Navigator.of(context).popUntil((route) => route.isFirst);
      setState(() => _perfilSeleccionado = perfil);
    } on ChatRepositoryException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              'No se pudo ${error.operation} '
              '(${error.firebaseException.code}).',
            ),
          ),
        );
    } on FirebaseException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              'No se pudo abrir el chat (${error.code}). '
              'Inténtalo de nuevo y verifica la conexión.',
            ),
          ),
        );
    }
  }

  Future<void> _abrirConversacion(ChatConversacion conversacion) async {
    try {
      final perfil = await widget.perfilRepository.cargarPerfilPublico(
        conversacion.otroUsuarioUid,
      );
      if (!mounted) return;
      if (perfil == null) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(content: Text('El perfil ya no está disponible.')),
          );
        return;
      }
      setState(() => _perfilSeleccionado = perfil);
    } on FirebaseException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('No se pudo abrir el chat (${error.code}).')),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = _currentUid;
    final perfilSeleccionado = _perfilSeleccionado;
    if (uid == null) {
      return const ApexPage(
        title: 'Chats',
        body: Center(child: Text('Inicia sesión para ver tus chats.')),
      );
    }

    if (perfilSeleccionado != null) {
      return ApexPage(
        title: perfilSeleccionado.nombre,
        subtitle: '@${perfilSeleccionado.nombreUsuario}',
        actions: [
          IconButton(
            key: const Key('chat_back_to_list'),
            tooltip: 'Volver a chats',
            onPressed: () => setState(() => _perfilSeleccionado = null),
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          const SizedBox(width: 8),
        ],
        body: _AccesoConversacion(
          uid: uid,
          perfil: perfilSeleccionado,
          chatRepository: widget.chatRepository,
          seguimientoRepository: widget.seguimientoRepository,
        ),
      );
    }

    return ApexPage(
      title: 'Chats',
      actions: [
        FilledButton(
          key: const Key('chats_search_button'),
          onPressed: _abrirBusqueda,
          child: const Text('BUSCAR'),
        ),
        const SizedBox(width: 4),
        OutlinedButton(
          key: const Key('chats_communities_button'),
          onPressed: _abrirComunidades,
          child: const Text('GRUPOS'),
        ),
        const SizedBox(width: 8),
      ],
      body: StreamBuilder<List<ChatConversacion>>(
        stream: _conversaciones,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            final codigo = snapshot.error is FirebaseException
                ? ' (${(snapshot.error! as FirebaseException).code})'
                : '';
            return Center(
              child: Text('No se pudieron cargar las conversaciones$codigo.'),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final conversaciones = snapshot.data!;
          if (conversaciones.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.chat_bubble_outline_rounded,
                      size: 40,
                      color: apexMuted,
                    ),
                    SizedBox(height: 12),
                    Text(
                      'Aún no hay conversaciones.',
                      style: TextStyle(
                        color: apexInk,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Pulsa BUSCAR, abre un perfil y toca "Enviar mensaje". '
                      'El chat aparecerá aquí. Para chatear, deben seguirse '
                      'mutuamente.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: apexMuted),
                    ),
                  ],
                ),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            itemCount: conversaciones.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final conversacion = conversaciones[index];
              return _FilaConversacion(
                conversacion: conversacion,
                perfilRepository: widget.perfilRepository,
                seguimientoRepository: widget.seguimientoRepository,
                currentUid: uid,
                alTocar: () => _abrirConversacion(conversacion),
              );
            },
          );
        },
      ),
    );
  }
}

class _FilaConversacion extends StatelessWidget {
  const _FilaConversacion({
    required this.conversacion,
    required this.perfilRepository,
    required this.seguimientoRepository,
    required this.currentUid,
    required this.alTocar,
  });

  final ChatConversacion conversacion;
  final PerfilRepository perfilRepository;
  final SeguimientoRepository seguimientoRepository;
  final String currentUid;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<PerfilPublico?>(
      future: perfilRepository.cargarPerfilPublico(conversacion.otroUsuarioUid),
      builder: (context, snapshot) {
        final perfil = snapshot.data;
        if (snapshot.hasError) {
          return const ListTile(title: Text('No se pudo cargar el perfil.'));
        }
        if (!snapshot.hasData || perfil == null) {
          return const ListTile(
            leading: CircleAvatar(child: Icon(Icons.person_outline_rounded)),
            title: Text('Cargando conversación...'),
          );
        }
        return StreamBuilder<bool>(
          stream: seguimientoRepository.observarSiSigue(currentUid, perfil.uid),
          builder: (context, sigo) {
            return StreamBuilder<bool>(
              stream: seguimientoRepository.observarSiSigue(
                perfil.uid,
                currentUid,
              ),
              builder: (context, meSigue) {
                final accesoMutuo = sigo.data == true && meSigue.data == true;
                return ListTile(
                  key: Key('conversation_${conversacion.id}'),
                  leading: CircleAvatar(
                    child: Text(
                      perfil.nombre.isEmpty
                          ? '?'
                          : perfil.nombre[0].toUpperCase(),
                    ),
                  ),
                  title: Text(perfil.nombre),
                  subtitle: Text(
                    accesoMutuo
                        ? '@${perfil.nombreUsuario}'
                        : 'Chat bloqueado: deben seguirse mutuamente',
                  ),
                  trailing: accesoMutuo
                      ? const Icon(Icons.chevron_right_rounded)
                      : const Icon(Icons.lock_outline_rounded),
                  onTap: alTocar,
                );
              },
            );
          },
        );
      },
    );
  }
}

class _AccesoConversacion extends StatelessWidget {
  const _AccesoConversacion({
    required this.uid,
    required this.perfil,
    required this.chatRepository,
    required this.seguimientoRepository,
  });

  final String uid;
  final PerfilPublico perfil;
  final ChatRepository chatRepository;
  final SeguimientoRepository seguimientoRepository;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<bool>(
      stream: seguimientoRepository.observarSiSigue(uid, perfil.uid),
      builder: (context, sigo) {
        if (sigo.hasError) {
          return const Center(
            child: Text('No se pudo validar el seguimiento.'),
          );
        }
        if (!sigo.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        return StreamBuilder<bool>(
          stream: seguimientoRepository.observarSiSigue(perfil.uid, uid),
          builder: (context, meSigue) {
            if (meSigue.hasError) {
              return const Center(
                child: Text('No se pudo validar el seguimiento.'),
              );
            }
            if (!meSigue.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            if (!sigo.data! || !meSigue.data!) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'El historial y el envío de mensajes están bloqueados '
                    'hasta que vuelvan a seguirse mutuamente.',
                    textAlign: TextAlign.center,
                  ),
                ),
              );
            }
            final chatId = ChatRepository.idChatDirecto(uid, perfil.uid);
            return _MensajesConversacion(
              key: ValueKey(chatId),
              uid: uid,
              chatId: chatId,
              chatRepository: chatRepository,
            );
          },
        );
      },
    );
  }
}

class _MensajesConversacion extends StatefulWidget {
  const _MensajesConversacion({
    super.key,
    required this.uid,
    required this.chatId,
    required this.chatRepository,
  });

  final String uid;
  final String chatId;
  final ChatRepository chatRepository;

  @override
  State<_MensajesConversacion> createState() => _MensajesConversacionState();
}

class _MensajesConversacionState extends State<_MensajesConversacion> {
  final _controladorMensaje = TextEditingController();
  late final Stream<List<MensajeChat>> _mensajes;
  bool _enviando = false;

  @override
  void initState() {
    super.initState();
    _mensajes = widget.chatRepository.observarMensajes(widget.chatId);
  }

  @override
  void dispose() {
    _controladorMensaje.dispose();
    super.dispose();
  }

  Future<void> _enviar() async {
    final texto = _controladorMensaje.text.trim();
    if (texto.isEmpty || _enviando) return;

    setState(() => _enviando = true);
    try {
      await widget.chatRepository.enviarMensaje(
        chatId: widget.chatId,
        emisorUid: widget.uid,
        texto: texto,
      );
      _controladorMensaje.clear();
    } on FirebaseException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              error.code == 'permission-denied'
                  ? 'El chat está bloqueado hasta que vuelvan a seguirse.'
                  : 'No se pudo enviar el mensaje (${error.code}).',
            ),
          ),
        );
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: StreamBuilder<List<MensajeChat>>(
            stream: _mensajes,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                final bloqueado =
                    snapshot.error is FirebaseException &&
                    (snapshot.error! as FirebaseException).code ==
                        'permission-denied';
                return Center(
                  child: Text(
                    bloqueado
                        ? 'El historial está bloqueado hasta que vuelvan a '
                              'seguirse mutuamente.'
                        : 'No se pudieron cargar los mensajes.',
                    textAlign: TextAlign.center,
                  ),
                );
              }
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final mensajes = snapshot.data!;
              if (mensajes.isEmpty) {
                return const Center(child: Text('Inicia la conversación.'));
              }
              return ListView.builder(
                reverse: true,
                padding: const EdgeInsets.all(16),
                itemCount: mensajes.length,
                itemBuilder: (context, index) {
                  final mensaje = mensajes[mensajes.length - index - 1];
                  final propio = mensaje.emisorUid == widget.uid;
                  return Align(
                    alignment: propio
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 300),
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: propio ? apexOrange : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        mensaje.texto,
                        style: TextStyle(
                          color: propio ? Colors.white : apexInk,
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const Key('chat_message_input'),
                    controller: _controladorMensaje,
                    minLines: 1,
                    maxLines: 4,
                    maxLength: 1000,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _enviar(),
                    decoration: const InputDecoration(
                      hintText: 'Escribe un mensaje',
                      counterText: '',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  key: const Key('chat_send_button'),
                  tooltip: 'Enviar mensaje',
                  onPressed: _enviando ? null : _enviar,
                  icon: _enviando
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.send_rounded),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

@Preview(name: 'Chats ApexVerse', group: 'ApexVerse')
Widget chatsScreenPreview() =>
    const MaterialApp(home: Scaffold(body: ChatsScreen()));
