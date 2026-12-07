import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:redsocial/db/db_helper.dart';
import 'package:redsocial/models/perfil_publico.dart';
import 'package:redsocial/models/perfil_usuario.dart';
import 'package:sqflite/sqflite.dart';

class PerfilRepository {
  const PerfilRepository({this.firestore});

  final FirebaseFirestore? firestore;

  FirebaseFirestore get _firestore => firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _perfilesPublicos =>
      _firestore.collection('perfiles_publicos');

  Future<PerfilUsuario> cargarPerfil(
    String firebaseUid, {
    required String nombreInicial,
    required String usuarioInicial,
  }) async {
    final db = await DBHelper.database;
    final filas = await db.query(
      'perfiles',
      where: 'firebase_uid = ?',
      whereArgs: [firebaseUid],
      limit: 1,
    );
    if (filas.isNotEmpty) {
      return PerfilUsuario.fromMap(filas.first);
    }

    final perfil = PerfilUsuario(
      nombre: nombreInicial,
      nombreUsuario: usuarioInicial,
      sobreMi: '',
    );
    await db.insert(
      'perfiles',
      perfil.toMap(firebaseUid),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return perfil;
  }

  Future<void> asegurarPerfilPublico(
    String firebaseUid,
    PerfilUsuario perfil,
  ) async {
    final referencia = _perfilesPublicos.doc(firebaseUid);
    await _firestore.runTransaction((transaccion) async {
      final existente = await transaccion.get(referencia);
      if (!existente.exists) {
        transaccion.set(
          referencia,
          PerfilPublico(
            uid: firebaseUid,
            nombre: perfil.nombre,
            nombreUsuario: perfil.nombreUsuario,
            sobreMi: perfil.sobreMi,
          ).toMap(),
        );
      }
    });
  }

  Future<void> guardarPerfil(String firebaseUid, PerfilUsuario perfil) async {
    final db = await DBHelper.database;
    await db.insert(
      'perfiles',
      perfil.toMap(firebaseUid),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    await _perfilesPublicos
        .doc(firebaseUid)
        .set(
          PerfilPublico(
            uid: firebaseUid,
            nombre: perfil.nombre,
            nombreUsuario: perfil.nombreUsuario,
            sobreMi: perfil.sobreMi,
          ).toMap(),
        );
  }

  Future<List<PerfilPublico>> buscarPerfilesPublicos(String consulta) async {
    final username = consulta
        .trim()
        .replaceFirst(RegExp(r'^@'), '')
        .toLowerCase();
    if (username.isEmpty) return const [];

    final resultado = await _perfilesPublicos
        .where('usernameSearch', isEqualTo: username)
        .limit(10)
        .get();

    final perfilesPorUsername = <String, PerfilPublico>{};
    for (final documento in resultado.docs) {
      final perfil = PerfilPublico.fromMap(documento.id, documento.data());
      perfilesPorUsername.putIfAbsent(
        perfil.nombreUsuario.toLowerCase(),
        () => perfil,
      );
    }
    return perfilesPorUsername.values.toList(growable: false);
  }

  Future<PerfilPublico?> cargarPerfilPublico(String firebaseUid) async {
    final documento = await _perfilesPublicos.doc(firebaseUid).get();
    final datos = documento.data();
    if (!documento.exists || datos == null) return null;
    return PerfilPublico.fromMap(documento.id, datos);
  }

  Future<String> guardarFoto(String firebaseUid, XFile foto) async {
    final directorioApp = await getApplicationDocumentsDirectory();
    final directorioFotos = Directory(
      path.join(directorioApp.path, 'fotos_perfil'),
    );
    await directorioFotos.create(recursive: true);

    final extension = path.extension(foto.path).toLowerCase();
    final extensionSegura =
        {'.jpg', '.jpeg', '.png', '.webp'}.contains(extension)
        ? extension
        : '.jpg';
    final destino = path.join(
      directorioFotos.path,
      '$firebaseUid$extensionSegura',
    );
    await File(foto.path).copy(destino);
    return destino;
  }
}
