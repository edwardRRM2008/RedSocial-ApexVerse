import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:redsocial/models/perfil_publico.dart';
import 'package:redsocial/screens/perfil_publico_screen.dart';
import 'package:redsocial/services/chat_repository.dart';
import 'package:redsocial/services/perfil_repository.dart';
import 'package:redsocial/services/seguimiento_repository.dart';
import 'package:redsocial/widgets/apex_ui.dart';

class BuscarUsuariosScreen extends StatefulWidget {
  const BuscarUsuariosScreen({
    super.key,
    required this.perfilRepository,
    this.currentUid,
    this.chatRepository = const ChatRepository(),
    this.seguimientoRepository = const SeguimientoRepository(),
    this.onOpenChat,
  });

  final PerfilRepository perfilRepository;
  final String? currentUid;
  final ChatRepository chatRepository;
  final SeguimientoRepository seguimientoRepository;
  final Future<void> Function(PerfilPublico perfil)? onOpenChat;

  @override
  State<BuscarUsuariosScreen> createState() => _BuscarUsuariosScreenState();
}

class _BuscarUsuariosScreenState extends State<BuscarUsuariosScreen> {
  final _controladorBusqueda = TextEditingController();
  Timer? _temporizador;
  List<PerfilPublico> _resultados = const [];
  String _consulta = '';
  String? _error;
  bool _intentoPropio = false;
  bool _cargando = false;
  int _idBusqueda = 0;

  @override
  void dispose() {
    _temporizador?.cancel();
    _controladorBusqueda.dispose();
    super.dispose();
  }

  void _alCambiarBusqueda(String texto) {
    final consulta = texto.trim().replaceFirst(RegExp(r'^@'), '');
    _temporizador?.cancel();
    final idBusqueda = ++_idBusqueda;

    setState(() {
      _consulta = consulta;
      _resultados = const [];
      _error = null;
      _intentoPropio = false;
      _cargando = consulta.isNotEmpty;
    });

    if (consulta.isEmpty) return;
    _temporizador = Timer(
      const Duration(milliseconds: 300),
      () => _buscar(consulta, idBusqueda),
    );
  }

  Future<void> _buscar(String consulta, int idBusqueda) async {
    try {
      final resultados = await widget.perfilRepository.buscarPerfilesPublicos(
        consulta,
      );
      if (!mounted || idBusqueda != _idBusqueda) return;
      final intentoPropio = resultados.any(
        (perfil) => perfil.uid == widget.currentUid,
      );
      setState(() {
        _resultados = resultados
            .where((perfil) => perfil.uid != widget.currentUid)
            .toList(growable: false);
        _intentoPropio = intentoPropio;
        _cargando = false;
      });
    } on FirebaseException {
      if (!mounted || idBusqueda != _idBusqueda) return;
      setState(() {
        _error = 'No se pudo buscar. Revisa tu conexión e inténtalo de nuevo.';
        _cargando = false;
      });
    } on FormatException {
      if (!mounted || idBusqueda != _idBusqueda) return;
      setState(() {
        _error = 'Los datos de perfil recibidos no son válidos.';
        _cargando = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: apexBackground,
      appBar: AppBar(
        title: const Text('Buscar usuarios'),
        backgroundColor: apexBackground,
        foregroundColor: apexInk,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: TextField(
              key: const Key('user_search_input'),
              controller: _controladorBusqueda,
              autofocus: true,
              textInputAction: TextInputAction.search,
              onChanged: _alCambiarBusqueda,
              decoration: InputDecoration(
                hintText: 'Buscar username exacto',
                prefixText: '@',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _consulta.isEmpty
                    ? null
                    : IconButton(
                        key: const Key('user_search_clear'),
                        tooltip: 'Limpiar búsqueda',
                        onPressed: _controladorBusqueda.clear,
                        icon: const Icon(Icons.close_rounded),
                      ),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: apexBorder),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: apexBorder),
                ),
              ),
            ),
          ),
          Expanded(child: _contenidoResultados()),
        ],
      ),
    );
  }

  Widget _contenidoResultados() {
    if (_cargando) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(_error!, textAlign: TextAlign.center),
        ),
      );
    }
    if (_consulta.isEmpty) {
      return const Center(child: Text('Escribe un username para buscar.'));
    }
    if (_resultados.isEmpty) {
      if (_intentoPropio) {
        return const Center(
          child: Text('No puedes iniciar un chat contigo mismo.'),
        );
      }
      return const Center(child: Text('No se encontraron usuarios.'));
    }

    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      itemCount: _resultados.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final perfil = _resultados[index];
        return ListTile(
          key: Key('user_search_result_${perfil.uid}'),
          contentPadding: const EdgeInsets.symmetric(vertical: 4),
          leading: CircleAvatar(
            backgroundColor: const Color(0xFFFFE6D5),
            child: Text(
              _iniciales(perfil.nombre),
              style: const TextStyle(
                color: apexInk,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          title: Text(
            perfil.nombre,
            style: const TextStyle(color: apexInk, fontWeight: FontWeight.w700),
          ),
          subtitle: Text('@${perfil.nombreUsuario}'),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => PerfilPublicoScreen(
                  perfil: perfil,
                  currentUid: widget.currentUid,
                  onOpenChat: widget.onOpenChat,
                  perfilRepository: widget.perfilRepository,
                  seguimientoRepository: widget.seguimientoRepository,
                ),
              ),
            );
          },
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
