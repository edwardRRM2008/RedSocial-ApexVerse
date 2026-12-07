import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:redsocial/models/perfil_usuario.dart';
import 'package:redsocial/services/perfil_repository.dart';
import 'package:sqflite/sqflite.dart';

const _naranjaPerfil = Color(0xFFF97316);

class EditarPerfilScreen extends StatefulWidget {
  const EditarPerfilScreen({
    super.key,
    required this.firebaseUid,
    required this.perfil,
    required this.perfilRepository,
  });

  final String firebaseUid;
  final PerfilUsuario perfil;
  final PerfilRepository perfilRepository;

  @override
  State<EditarPerfilScreen> createState() => _EditarPerfilScreenState();
}

class _EditarPerfilScreenState extends State<EditarPerfilScreen> {
  final _formKey = GlobalKey<FormState>();
  final _imagePicker = ImagePicker();
  late final TextEditingController _nombreController;
  late final TextEditingController _usuarioController;
  late final TextEditingController _sobreMiController;
  XFile? _fotoSeleccionada;
  bool _seleccionandoFoto = false;
  bool _guardando = false;

  @override
  void initState() {
    super.initState();
    _nombreController = TextEditingController(text: widget.perfil.nombre);
    _usuarioController = TextEditingController(
      text: widget.perfil.nombreUsuario,
    );
    _sobreMiController = TextEditingController(text: widget.perfil.sobreMi);
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _usuarioController.dispose();
    _sobreMiController.dispose();
    super.dispose();
  }

  Future<void> _seleccionarFoto() async {
    setState(() => _seleccionandoFoto = true);
    try {
      final foto = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1600,
        maxHeight: 1600,
      );
      if (foto != null && mounted) {
        setState(() => _fotoSeleccionada = foto);
      }
    } on MissingPluginException {
      if (!mounted) return;
      _mostrarError(
        'La galería aún no está disponible. Cierra y vuelve a iniciar '
        'la aplicación.',
      );
    } on PlatformException catch (error) {
      if (!mounted) return;
      _mostrarError('No se pudo abrir la galería (${error.code}).');
    } finally {
      if (mounted) setState(() => _seleccionandoFoto = false);
    }
  }

  Future<void> _guardar() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _guardando = true);
    try {
      var fotoPath = widget.perfil.fotoPath;
      if (_fotoSeleccionada != null) {
        fotoPath = await widget.perfilRepository.guardarFoto(
          widget.firebaseUid,
          _fotoSeleccionada!,
        );
      }

      final perfilActualizado = PerfilUsuario(
        nombre: _nombreController.text.trim(),
        nombreUsuario: _usuarioController.text.trim(),
        sobreMi: _sobreMiController.text.trim(),
        fotoPath: fotoPath,
      );
      await widget.perfilRepository.guardarPerfil(
        widget.firebaseUid,
        perfilActualizado,
      );
      if (!mounted) return;
      Navigator.of(context).pop(perfilActualizado);
    } on FileSystemException {
      if (!mounted) return;
      _mostrarError('No se pudo guardar la foto en este dispositivo.');
    } on DatabaseException {
      if (!mounted) return;
      _mostrarError('No se pudieron guardar los cambios del perfil.');
    } on FirebaseException {
      if (!mounted) return;
      _mostrarError(
        'Los cambios se guardaron en el dispositivo, pero no se sincronizaron '
        'con la búsqueda de usuarios.',
      );
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  String? _validarNombre(String? valor) {
    final nombre = valor?.trim() ?? '';
    if (nombre.length < 2) {
      return 'Ingresa un nombre de al menos 2 caracteres';
    }
    if (nombre.length > 100) return 'El nombre no puede superar 100 caracteres';
    return null;
  }

  String? _validarUsuario(String? valor) {
    final usuario = valor?.trim() ?? '';
    if (usuario.isEmpty) return 'Ingresa tu nombre de usuario';
    if (usuario.length > 64) {
      return 'El nombre de usuario no puede superar 64 caracteres';
    }
    if (!RegExp(r'^[a-zA-Z0-9._+-]+$').hasMatch(usuario)) {
      return 'Usa solo letras, números, puntos, guiones o signos +';
    }
    return null;
  }

  void _mostrarError(String mensaje) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(mensaje)));
  }

  @override
  Widget build(BuildContext context) {
    final imagenPath = _fotoSeleccionada?.path ?? widget.perfil.fotoPath;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F7),
      appBar: AppBar(
        title: const Text('Editar perfil'),
        backgroundColor: const Color(0xFFF5F5F7),
        foregroundColor: const Color(0xFF0B0B0F),
        elevation: 0,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  Center(
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 54,
                          backgroundColor: const Color(0xFFFFD3B4),
                          backgroundImage: imagenPath == null
                              ? null
                              : FileImage(File(imagenPath)),
                          child: imagenPath == null
                              ? const Icon(
                                  Icons.person,
                                  size: 54,
                                  color: Color(0xFF0B0B0F),
                                )
                              : null,
                        ),
                        const SizedBox(height: 12),
                        TextButton.icon(
                          key: const Key('edit_profile_change_photo'),
                          onPressed: _seleccionandoFoto
                              ? null
                              : _seleccionarFoto,
                          icon: _seleccionandoFoto
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.photo_library_outlined),
                          label: Text(
                            _seleccionandoFoto
                                ? 'Abriendo galería...'
                                : 'Cambiar foto',
                          ),
                          style: TextButton.styleFrom(
                            foregroundColor: _naranjaPerfil,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  TextFormField(
                    key: const Key('edit_profile_name'),
                    controller: _nombreController,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    maxLength: 100,
                    decoration: const InputDecoration(
                      labelText: 'Nombre',
                      border: OutlineInputBorder(),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    validator: _validarNombre,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    key: const Key('edit_profile_username'),
                    controller: _usuarioController,
                    textInputAction: TextInputAction.next,
                    maxLength: 64,
                    decoration: const InputDecoration(
                      labelText: 'Nombre de usuario',
                      prefixText: '@',
                      border: OutlineInputBorder(),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    validator: _validarUsuario,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    key: const Key('edit_profile_about'),
                    controller: _sobreMiController,
                    maxLines: 4,
                    maxLength: 200,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Sobre mí',
                      alignLabelWithHint: true,
                      border: OutlineInputBorder(),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    height: 52,
                    child: FilledButton(
                      key: const Key('edit_profile_save'),
                      onPressed: _guardando ? null : _guardar,
                      style: FilledButton.styleFrom(
                        backgroundColor: _naranjaPerfil,
                        foregroundColor: Colors.white,
                      ),
                      child: _guardando
                          ? const SizedBox(
                              height: 22,
                              width: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text('Guardar cambios'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
