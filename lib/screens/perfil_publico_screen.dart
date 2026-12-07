import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:redsocial/models/perfil_publico.dart';
import 'package:redsocial/services/perfil_repository.dart';
import 'package:redsocial/services/seguimiento_repository.dart';
import 'package:redsocial/widgets/apex_ui.dart';
import 'package:redsocial/widgets/seguimiento_stats.dart';

class PerfilPublicoScreen extends StatefulWidget {
  const PerfilPublicoScreen({
    super.key,
    required this.perfil,
    this.currentUid,
    this.onOpenChat,
    this.perfilRepository = const PerfilRepository(),
    this.seguimientoRepository = const SeguimientoRepository(),
  });

  final PerfilPublico perfil;
  final String? currentUid;
  final Future<void> Function(PerfilPublico perfil)? onOpenChat;
  final PerfilRepository perfilRepository;
  final SeguimientoRepository seguimientoRepository;

  @override
  State<PerfilPublicoScreen> createState() => _PerfilPublicoScreenState();
}

class _PerfilPublicoScreenState extends State<PerfilPublicoScreen> {
  bool _actualizandoSeguimiento = false;

  Future<void> _alternarSeguimiento(bool sigue) async {
    final uid = widget.currentUid;
    if (uid == null || _actualizandoSeguimiento) return;

    setState(() => _actualizandoSeguimiento = true);
    try {
      if (sigue) {
        await widget.seguimientoRepository.dejarDeSeguir(
          uid,
          widget.perfil.uid,
        );
      } else {
        await widget.seguimientoRepository.seguir(uid, widget.perfil.uid);
      }
    } on FirebaseException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              'No se pudo actualizar el seguimiento (${error.code}).',
            ),
          ),
        );
    } finally {
      if (mounted) setState(() => _actualizandoSeguimiento = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final perfil = widget.perfil;
    final uid = widget.currentUid;
    final puedeMostrarSeguimiento = uid != null && uid != perfil.uid;

    return ApexPage(
      title: 'Perfil',
      subtitle: '@${perfil.nombreUsuario}',
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          ApexCard(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 42,
                  backgroundColor: const Color(0xFFFFD3B4),
                  child: Text(
                    _iniciales(perfil.nombre),
                    style: const TextStyle(
                      color: apexInk,
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  perfil.nombre,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: apexInk,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  key: const Key('public_profile_username'),
                  '@${perfil.nombreUsuario}',
                  style: const TextStyle(color: apexMuted),
                ),
                if (puedeMostrarSeguimiento) ...[
                  const SizedBox(height: 16),
                  _accionesSeguimiento(uid, perfil),
                ],
              ],
            ),
          ),
          if (uid != null)
            SeguimientoStats(
              uid: perfil.uid,
              viewerUid: uid,
              seguimientoRepository: widget.seguimientoRepository,
              perfilRepository: widget.perfilRepository,
            ),
          const ApexSectionTitle('Sobre mí'),
          ApexCard(
            child: Text(
              perfil.sobreMi.isEmpty
                  ? 'Este usuario aún no ha agregado una descripción.'
                  : perfil.sobreMi,
              style: const TextStyle(color: apexMuted, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _accionesSeguimiento(String uid, PerfilPublico perfil) {
    return StreamBuilder<bool>(
      stream: widget.seguimientoRepository.observarSiSigue(uid, perfil.uid),
      builder: (context, sigo) {
        if (sigo.hasError) {
          return const Text('No se pudo cargar el seguimiento.');
        }
        if (!sigo.hasData) {
          return const CircularProgressIndicator();
        }

        final sigue = sigo.data!;
        return Column(
          children: [
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                key: const Key('profile_follow_button'),
                onPressed: _actualizandoSeguimiento
                    ? null
                    : () => _alternarSeguimiento(sigue),
                child: _actualizandoSeguimiento
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(sigue ? 'Siguiendo' : 'Seguir'),
              ),
            ),
            const SizedBox(height: 8),
            StreamBuilder<bool>(
              stream: widget.seguimientoRepository.observarSiSigue(
                perfil.uid,
                uid,
              ),
              builder: (context, meSigue) {
                if (meSigue.hasError) {
                  return const Text('No se pudo comprobar el acceso al chat.');
                }
                if (!meSigue.hasData) {
                  return const SizedBox.shrink();
                }
                if (!sigue || !meSigue.data!) {
                  return const Text(
                    'Para chatear, deben seguirse mutuamente.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: apexMuted, fontSize: 12),
                  );
                }
                return SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    key: const Key('profile_open_chat_button'),
                    onPressed: widget.onOpenChat == null
                        ? null
                        : () => widget.onOpenChat!(perfil),
                    icon: const Icon(Icons.chat_bubble_outline_rounded),
                    label: const Text('Enviar mensaje'),
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }

  String _iniciales(String nombre) {
    final partes = nombre
        .trim()
        .split(RegExp(r'\s+'))
        .where((parte) => parte.isNotEmpty)
        .take(2);
    final iniciales = partes.map((parte) => parte[0]).join().toUpperCase();
    return iniciales.isEmpty ? '?' : iniciales;
  }
}
