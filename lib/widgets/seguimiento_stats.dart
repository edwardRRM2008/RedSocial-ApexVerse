import 'package:flutter/material.dart';
import 'package:redsocial/models/perfil_publico.dart';
import 'package:redsocial/screens/perfil_publico_screen.dart';
import 'package:redsocial/services/perfil_repository.dart';
import 'package:redsocial/services/seguimiento_repository.dart';
import 'package:redsocial/widgets/apex_ui.dart';

class SeguimientoStats extends StatefulWidget {
  const SeguimientoStats({
    super.key,
    required this.uid,
    this.viewerUid,
    required this.seguimientoRepository,
    required this.perfilRepository,
  });

  final String uid;
  final String? viewerUid;
  final SeguimientoRepository seguimientoRepository;
  final PerfilRepository perfilRepository;

  @override
  State<SeguimientoStats> createState() => _SeguimientoStatsState();
}

class _SeguimientoStatsState extends State<SeguimientoStats> {
  late Stream<List<String>> _seguidores;
  late Stream<List<String>> _seguidos;

  @override
  void initState() {
    super.initState();
    _crearStreams();
  }

  @override
  void didUpdateWidget(covariant SeguimientoStats oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.uid != widget.uid ||
        oldWidget.seguimientoRepository != widget.seguimientoRepository) {
      _crearStreams();
    }
  }

  void _crearStreams() {
    _seguidores = widget.seguimientoRepository.observarSeguidores(widget.uid);
    _seguidos = widget.seguimientoRepository.observarSeguidos(widget.uid);
  }

  @override
  Widget build(BuildContext context) {
    return ApexCard(
      child: Row(
        children: [
          Expanded(
            child: _ContadorSeguimiento(
              etiqueta: 'Seguidores',
              stream: _seguidores,
              onTap: (uids) => _mostrarLista(context, 'Seguidores', uids),
            ),
          ),
          Container(height: 36, width: 1, color: apexBorder),
          Expanded(
            child: _ContadorSeguimiento(
              etiqueta: 'Seguidos',
              stream: _seguidos,
              onTap: (uids) => _mostrarLista(context, 'Seguidos', uids),
            ),
          ),
        ],
      ),
    );
  }

  void _mostrarLista(BuildContext context, String titulo, List<String> uids) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: apexBackground,
      builder: (_) => _ListaSeguimiento(
        titulo: titulo,
        uids: uids,
        perfilRepository: widget.perfilRepository,
        viewerUid: widget.viewerUid,
      ),
    );
  }
}

class _ContadorSeguimiento extends StatelessWidget {
  const _ContadorSeguimiento({
    required this.etiqueta,
    required this.stream,
    required this.onTap,
  });

  final String etiqueta;
  final Stream<List<String>> stream;
  final ValueChanged<List<String>> onTap;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<String>>(
      stream: stream,
      builder: (context, snapshot) {
        return InkWell(
          onTap: snapshot.hasData ? () => onTap(snapshot.data!) : null,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              children: [
                Text(
                  snapshot.hasError
                      ? '—'
                      : snapshot.hasData
                      ? '${snapshot.data!.length}'
                      : '…',
                  style: const TextStyle(
                    color: apexInk,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  etiqueta,
                  style: const TextStyle(color: apexMuted, fontSize: 12),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ListaSeguimiento extends StatelessWidget {
  const _ListaSeguimiento({
    required this.titulo,
    required this.uids,
    required this.perfilRepository,
    required this.viewerUid,
  });

  final String titulo;
  final List<String> uids;
  final PerfilRepository perfilRepository;
  final String? viewerUid;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.75,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      titulo,
                      style: const TextStyle(
                        color: apexInk,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Cerrar',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            Expanded(
              child: uids.isEmpty
                  ? const Center(child: Text('La lista está vacía.'))
                  : ListView.builder(
                      itemCount: uids.length,
                      itemBuilder: (context, index) => _FilaUsuarioSeguimiento(
                        uid: uids[index],
                        perfilRepository: perfilRepository,
                        viewerUid: viewerUid,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilaUsuarioSeguimiento extends StatelessWidget {
  const _FilaUsuarioSeguimiento({
    required this.uid,
    required this.perfilRepository,
    required this.viewerUid,
  });

  final String uid;
  final PerfilRepository perfilRepository;
  final String? viewerUid;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<PerfilPublico?>(
      future: perfilRepository.cargarPerfilPublico(uid),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const ListTile(title: Text('No se pudo cargar el perfil.'));
        }
        if (!snapshot.hasData) {
          return const ListTile(
            leading: CircleAvatar(child: Icon(Icons.person_outline_rounded)),
            title: Text('Cargando perfil...'),
          );
        }
        final perfil = snapshot.data;
        if (perfil == null) {
          return const ListTile(title: Text('Perfil no disponible.'));
        }
        return ListTile(
          leading: const CircleAvatar(
            child: Icon(Icons.person_outline_rounded),
          ),
          title: Text(perfil.nombre),
          subtitle: Text('@${perfil.nombreUsuario}'),
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => PerfilPublicoScreen(
                  perfil: perfil,
                  currentUid: viewerUid,
                  perfilRepository: perfilRepository,
                ),
              ),
            );
          },
        );
      },
    );
  }
}
