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
import 'package:redsocial/widgets/apex_ui.dart';
import 'package:sqflite/sqflite.dart';

class PerfilScreen extends StatefulWidget {
  const PerfilScreen({
    super.key,
    this.authService = const AuthService(),
    this.perfilRepository = const PerfilRepository(),
    this.firebaseUid,
  });

  final AuthService authService;
  final PerfilRepository perfilRepository;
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
        _perfil = const PerfilUsuario(
          nombre: 'Edward Martínez',
          nombreUsuario: 'edward_m',
          sobreMi: 'Gamer, creador y fan de las buenas partidas.',
        );
        _cargandoPerfil = false;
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
                      const _EstadoPerfil(),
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
                const ApexCard(
                  child: Row(
                    children: [
                      _EstadisticaPerfil(
                        valor: '24',
                        etiqueta: 'Publicaciones',
                      ),
                      _SeparadorEstadistica(),
                      _EstadisticaPerfil(valor: '1.2k', etiqueta: 'Seguidores'),
                      _SeparadorEstadistica(),
                      _EstadisticaPerfil(valor: '380', etiqueta: 'Siguiendo'),
                    ],
                  ),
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
                const ApexSectionTitle('Mis juegos'),
                const Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _EtiquetaJuego('Apex Legends', Icons.bolt_rounded),
                    _EtiquetaJuego('Valorant', Icons.gps_fixed_rounded),
                    _EtiquetaJuego('Overwatch 2', Icons.shield_outlined),
                  ],
                ),
                const SizedBox(height: 8),
                const ApexSectionTitle('Actividad reciente'),
                const ApexCard(
                  child: Row(
                    children: [
                      Icon(
                        Icons.emoji_events_outlined,
                        color: apexOrange,
                        size: 28,
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Ganaste una partida 1 a 1',
                          style: TextStyle(
                            color: apexInk,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text('hace 2 h', style: TextStyle(color: apexMuted)),
                    ],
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

class _EstadoPerfil extends StatelessWidget {
  const _EstadoPerfil();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFFFFF1E8),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Padding(
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Text(
          'EN LÍNEA',
          style: TextStyle(
            color: apexOrange,
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.7,
          ),
        ),
      ),
    );
  }
}

class _EstadisticaPerfil extends StatelessWidget {
  const _EstadisticaPerfil({required this.valor, required this.etiqueta});

  final String valor;
  final String etiqueta;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            valor,
            style: const TextStyle(
              color: apexInk,
              fontSize: 19,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            etiqueta,
            textAlign: TextAlign.center,
            style: const TextStyle(color: apexMuted, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

class _SeparadorEstadistica extends StatelessWidget {
  const _SeparadorEstadistica();

  @override
  Widget build(BuildContext context) {
    return Container(height: 34, width: 1, color: apexBorder);
  }
}

class _EtiquetaJuego extends StatelessWidget {
  const _EtiquetaJuego(this.nombre, this.icono);

  final String nombre;
  final IconData icono;

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(icono, color: apexOrange, size: 17),
      label: Text(nombre),
      backgroundColor: Colors.white,
      side: const BorderSide(color: apexBorder),
      labelStyle: const TextStyle(color: apexInk, fontWeight: FontWeight.w600),
    );
  }
}

@Preview(name: 'Perfil ApexVerse', group: 'ApexVerse')
Widget perfilScreenPreview() => const MaterialApp(
  home: Scaffold(body: PerfilScreen(firebaseUid: 'perfil-preview')),
);
