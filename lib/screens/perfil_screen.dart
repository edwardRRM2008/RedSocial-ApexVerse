import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:redsocial/models/perfil_usuario.dart';
import 'package:redsocial/screens/editar_perfil_screen.dart';
import 'package:redsocial/screens/login_screen.dart';
import 'package:redsocial/services/auth_service.dart';
import 'package:redsocial/services/perfil_repository.dart';
import 'package:redsocial/services/seguimiento_repository.dart';
import 'package:redsocial/widgets/apex_ui.dart';
import 'package:redsocial/widgets/seguimiento_stats.dart';
import 'package:sqflite/sqflite.dart';

class PerfilScreen extends StatefulWidget {
  const PerfilScreen({
    super.key,
    this.authService = const AuthService(),
    this.perfilRepository = const PerfilRepository(),
    this.seguimientoRepository = const SeguimientoRepository(),
    this.firebaseUid,
  });

  final AuthService authService;
  final PerfilRepository perfilRepository;
  final SeguimientoRepository seguimientoRepository;
  final String? firebaseUid;

  @override
  State<PerfilScreen> createState() => _PerfilScreenState();
}

class _PerfilScreenState extends State<PerfilScreen> {
  bool _cerrandoSesion = false;
  bool _cargandoPerfil = true;
  PerfilUsuario? _perfil;
  String? _firebaseUid;
  bool _errorAlCargar = false;

  @override
  void initState() {
    super.initState();
    _cargarPerfil();
  }

  Future<void> _cargarPerfil() async {
    if (widget.firebaseUid == null && Firebase.apps.isEmpty) {
      setState(() {
        _cargandoPerfil = false;
        _errorAlCargar = true;
      });
      return;
    }

    final usuario = widget.firebaseUid == null
        ? FirebaseAuth.instance.currentUser
        : null;
    final firebaseUid = widget.firebaseUid ?? usuario?.uid;
    if (firebaseUid == null) {
      setState(() {
        _cargandoPerfil = false;
        _errorAlCargar = true;
      });
      return;
    }

    final usuarioInicial = usuario?.email?.split('@').first ?? 'usuario';
    try {
      final perfil = await widget.perfilRepository.cargarPerfil(
        firebaseUid,
        nombreInicial: usuario?.displayName ?? usuarioInicial,
        usuarioInicial: usuarioInicial,
      );
      if (!mounted) return;
      setState(() {
        _firebaseUid = firebaseUid;
        _perfil = perfil;
        _cargandoPerfil = false;
      });
      if (widget.firebaseUid == null) {
        try {
          await widget.perfilRepository.asegurarPerfilPublico(
            firebaseUid,
            perfil,
          );
        } on FirebaseException catch (error) {
          if (!mounted) return;
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(
                  'No se pudo sincronizar tu perfil para la búsqueda '
                  '(${error.code}).',
                ),
              ),
            );
        }
      }
    } on DatabaseException {
      if (!mounted) return;
      setState(() {
        _cargandoPerfil = false;
        _errorAlCargar = true;
      });
    }
  }

  Future<void> _editarPerfil() async {
    final firebaseUid = _firebaseUid;
    final perfil = _perfil;
    if (firebaseUid == null || perfil == null) return;

    final perfilActualizado = await Navigator.of(context).push<PerfilUsuario>(
      MaterialPageRoute<PerfilUsuario>(
        builder: (_) => EditarPerfilScreen(
          firebaseUid: firebaseUid,
          perfil: perfil,
          perfilRepository: widget.perfilRepository,
        ),
      ),
    );
    if (perfilActualizado == null || !mounted) return;
    setState(() => _perfil = perfilActualizado);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Perfil actualizado.')));
  }

  Future<void> _cerrarSesion() async {
    setState(() => _cerrandoSesion = true);
    try {
      await widget.authService.signOut();
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
        (_) => false,
      );
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(AuthService.messageForError(error))),
        );
    } finally {
      if (mounted) setState(() => _cerrandoSesion = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final perfil = _perfil;
    return ApexPage(
      title: 'Mi perfil',
      subtitle: 'Tu espacio en ApexVerse',
      actions: [
        IconButton(
          tooltip: 'Configuración',
          onPressed: () => showApexMessage(context, 'Próximamente'),
          icon: const Icon(Icons.settings_outlined),
        ),
        IconButton(
          key: const Key('profile_logout_button'),
          tooltip: 'Cerrar sesión',
          onPressed: _cerrandoSesion ? null : _cerrarSesion,
          icon: _cerrandoSesion
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.logout_rounded),
        ),
        const SizedBox(width: 8),
      ],
      body: _cargandoPerfil
          ? const Center(child: CircularProgressIndicator())
          : _errorAlCargar || perfil == null
          ? Center(
              child: Text(
                _firebaseUid == null
                    ? 'Inicia sesión para ver tu perfil.'
                    : 'No se pudo cargar el perfil.',
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              children: [
                ApexCard(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 42,
                        backgroundColor: const Color(0xFFFFD3B4),
                        backgroundImage: perfil.fotoPath == null
                            ? null
                            : FileImage(File(perfil.fotoPath!)),
                        child: perfil.fotoPath == null
                            ? Text(
                                _iniciales(perfil.nombre),
                                style: const TextStyle(
                                  color: apexInk,
                                  fontSize: 26,
                                  fontWeight: FontWeight.w800,
                                ),
                              )
                            : null,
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
                        '@${perfil.nombreUsuario}',
                        style: const TextStyle(color: apexMuted),
                      ),
                      const SizedBox(height: 12),
                      const SizedBox(height: 16),
                      OutlinedButton.icon(
                        key: const Key('profile_edit_button'),
                        onPressed: _editarPerfil,
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        label: const Text('Editar perfil'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: apexInk,
                          side: const BorderSide(color: apexBorder),
                          shape: const StadiumBorder(),
                        ),
                      ),
                    ],
                  ),
                ),
                if (Firebase.apps.isNotEmpty && _firebaseUid != null)
                  SeguimientoStats(
                    uid: _firebaseUid!,
                    viewerUid: _firebaseUid,
                    seguimientoRepository: widget.seguimientoRepository,
                    perfilRepository: widget.perfilRepository,
                  ),
                const ApexSectionTitle('Sobre mí'),
                ApexCard(
                  child: Text(
                    perfil.sobreMi.isEmpty
                        ? 'Aún no has agregado una descripción.'
                        : perfil.sobreMi,
                    style: const TextStyle(color: apexMuted, height: 1.5),
                  ),
                ),
              ],
            ),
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

@Preview(name: 'Perfil ApexVerse', group: 'ApexVerse')
Widget perfilScreenPreview() => const MaterialApp(
  home: Scaffold(body: PerfilScreen(firebaseUid: 'perfil-preview')),
);
