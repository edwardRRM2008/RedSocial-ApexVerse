import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:redsocial/db/db_helper.dart';
import 'package:redsocial/models/perfil_usuario.dart';
import 'package:sqflite/sqflite.dart';

class PerfilRepository {
  const PerfilRepository();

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
    await guardarPerfil(firebaseUid, perfil);
    return perfil;
  }

  Future<void> guardarPerfil(String firebaseUid, PerfilUsuario perfil) async {
    final db = await DBHelper.database;
    await db.insert(
      'perfiles',
      perfil.toMap(firebaseUid),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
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
