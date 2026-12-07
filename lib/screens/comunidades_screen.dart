import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:redsocial/models/comunidad.dart';
import 'package:redsocial/models/mensaje_chat.dart';
import 'package:redsocial/services/comunidad_repository.dart';
import 'package:redsocial/widgets/apex_ui.dart';

class ComunidadesScreen extends StatefulWidget {
  const ComunidadesScreen({
    super.key,
    this.comunidadRepository = const ComunidadRepository(),
    this.firebaseUid,
  });

  final ComunidadRepository comunidadRepository;
  final String? firebaseUid;

  @override
  State<ComunidadesScreen> createState() => _ComunidadesScreenState();
}

class _ComunidadesScreenState extends State<ComunidadesScreen> {
  final _controladorBusqueda = TextEditingController();
  final _controladorMensaje = TextEditingController();
  String _consulta = '';
  Comunidad? _comunidadSeleccionada;
  bool _enviando = false;

  String? get _uid =>
      widget.firebaseUid ??
      (Firebase.apps.isEmpty ? null : FirebaseAuth.instance.currentUser?.uid);

  @override
  void dispose() {
    _controladorBusqueda.dispose();
    _controladorMensaje.dispose();
    super.dispose();
  }

  Future<void> _crearComunidad() async {
    final uid = _uid;
    if (uid == null) {
      showApexMessage(context, 'Inicia sesión para crear una comunidad.');
      return;
    }

    final nombre = TextEditingController();
    final descripcion = TextEditingController();
    final categoria = TextEditingController();
    final creado = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Crear comunidad'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nombre,
                maxLength: 60,
                decoration: const InputDecoration(labelText: 'Nombre'),
              ),
              TextField(
                controller: descripcion,
                maxLength: 300,
                minLines: 2,
                maxLines: 4,
                decoration: const InputDecoration(labelText: 'Descripción'),
              ),
              TextField(
                controller: categoria,
                maxLength: 40,
                decoration: const InputDecoration(labelText: 'Categoría'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Crear'),
          ),
        ],
      ),
    );
    if (creado != true) {
      nombre.dispose();
      descripcion.dispose();
      categoria.dispose();
      return;
    }

    try {
      await widget.comunidadRepository.crearComunidad(
        creadorUid: uid,
        nombre: nombre.text,
        descripcion: descripcion.text,
        categoria: categoria.text,
      );
      if (mounted) showApexMessage(context, 'Comunidad creada.');
    } on ArgumentError catch (error) {
      if (mounted) {
        showApexMessage(
          context,
          error.message?.toString() ?? 'Datos no válidos.',
        );
      }
    } on FirebaseException catch (error) {
      if (mounted) {
        showApexMessage(context, 'No se pudo crear (${error.code}).');
      }
    } finally {
      nombre.dispose();
      descripcion.dispose();
      categoria.dispose();
    }
  }

  Future<void> _unirse(Comunidad comunidad) async {
    final uid = _uid;
    if (uid == null) {
      showApexMessage(context, 'Inicia sesión para unirte.');
      return;
    }
    try {
      await widget.comunidadRepository.unirse(comunidad.id, uid);
    } on FirebaseException catch (error) {
      if (mounted) {
        showApexMessage(context, 'No se pudo unir (${error.code}).');
      }
    }
  }

  Future<void> _enviarMensaje() async {
    final uid = _uid;
    final comunidad = _comunidadSeleccionada;
    final texto = _controladorMensaje.text.trim();
    if (uid == null || comunidad == null || texto.isEmpty || _enviando) return;
    setState(() => _enviando = true);
    try {
      await widget.comunidadRepository.enviarMensaje(
        comunidadId: comunidad.id,
        emisorUid: uid,
        texto: texto,
      );
      _controladorMensaje.clear();
    } on FirebaseException catch (error) {
      if (mounted) {
        showApexMessage(context, 'No se pudo enviar (${error.code}).');
      }
    } on ArgumentError catch (error) {
      if (mounted) {
        showApexMessage(
          context,
          error.message?.toString() ?? 'Mensaje no válido.',
        );
      }
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final comunidad = _comunidadSeleccionada;
    if (comunidad != null) {
      return ApexPage(
        title: comunidad.nombre,
        subtitle: 'Chat grupal · ${comunidad.miembros} miembros',
        actions: [
          IconButton(
            key: const Key('community_chat_back'),
            tooltip: 'Volver a comunidades',
            onPressed: () => setState(() => _comunidadSeleccionada = null),
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          const SizedBox(width: 8),
        ],
        body: _chatComunidad(comunidad),
      );
    }

    return ApexPage(
      title: 'Comunidades',
      actions: [
        IconButton(
          key: const Key('community_create_button'),
          tooltip: 'Crear comunidad',
          onPressed: _crearComunidad,
          icon: const Icon(Icons.add_circle_outline_rounded),
        ),
        const SizedBox(width: 8),
      ],
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: TextField(
              key: const Key('community_search_input'),
              controller: _controladorBusqueda,
              onChanged: (value) =>
                  setState(() => _consulta = value.trim().toLowerCase()),
              decoration: apexSearchDecoration('Buscar comunidades'),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Comunidad>>(
              stream: widget.comunidadRepository.observarComunidades(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(
                    child: Text('No se pudieron cargar las comunidades.'),
                  );
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final comunidades = snapshot.data!
                    .where(
                      (comunidad) =>
                          comunidad.nombre.toLowerCase().contains(_consulta) ||
                          comunidad.categoria.toLowerCase().contains(_consulta),
                    )
                    .toList();
                if (comunidades.isEmpty) {
                  return const Center(
                    key: Key('communities_empty_state'),
                    child: Text('Aún no hay comunidades disponibles.'),
                  );
                }
                return ListView.builder(
                  key: const Key('community_list'),
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                  itemCount: comunidades.length,
                  itemBuilder: (context, index) =>
                      _tarjetaComunidad(comunidades[index]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _tarjetaComunidad(Comunidad comunidad) {
    final uid = _uid;
    return ApexCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            comunidad.nombre,
            key: Key('community_card_${comunidad.id}'),
            style: const TextStyle(
              color: apexInk,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${comunidad.categoria} · ${comunidad.miembros} miembros',
            style: const TextStyle(color: apexMuted),
          ),
          const SizedBox(height: 8),
          Text(comunidad.descripcion),
          const SizedBox(height: 8),
          if (uid != null)
            Align(
              alignment: Alignment.centerRight,
              child: StreamBuilder<bool>(
                stream: widget.comunidadRepository.observarSiEsMiembro(
                  comunidad.id,
                  uid,
                ),
                builder: (context, snapshot) {
                  final esMiembro = snapshot.data ?? false;
                  return FilledButton.tonal(
                    key: Key('community_open_${comunidad.id}'),
                    onPressed: esMiembro
                        ? () =>
                              setState(() => _comunidadSeleccionada = comunidad)
                        : () => _unirse(comunidad),
                    child: Text(esMiembro ? 'Abrir chat' : 'Unirme al chat'),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _chatComunidad(Comunidad comunidad) {
    final uid = _uid;
    if (uid == null) {
      return const Center(child: Text('Inicia sesión para chatear.'));
    }
    return Column(
      children: [
        Expanded(
          child: StreamBuilder<List<MensajeChat>>(
            stream: widget.comunidadRepository.observarMensajes(comunidad.id),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return const Center(
                  child: Text('No se pudieron cargar los mensajes.'),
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
                key: const Key('community_messages'),
                reverse: true,
                padding: const EdgeInsets.all(16),
                itemCount: mensajes.length,
                itemBuilder: (context, index) {
                  final mensaje = mensajes[mensajes.length - index - 1];
                  final propio = mensaje.emisorUid == uid;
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
                    key: const Key('community_message_input'),
                    controller: _controladorMensaje,
                    maxLength: 1000,
                    minLines: 1,
                    maxLines: 4,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _enviarMensaje(),
                    decoration: const InputDecoration(
                      hintText: 'Escribe al grupo',
                      counterText: '',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  key: const Key('community_send_button'),
                  onPressed: _enviando ? null : _enviarMensaje,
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

@Preview(name: 'Comunidades ApexVerse', group: 'ApexVerse')
Widget comunidadesScreenPreview() =>
    const MaterialApp(home: Scaffold(body: ComunidadesScreen()));
