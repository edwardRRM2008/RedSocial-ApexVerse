import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DBHelper {
  static Database? _database;

  // Obtiene la base de datos (la crea si no existe)
  static Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  static Future<Database> _initDB() async {
    final path = join(await getDatabasesPath(), 'redsocial.db');

    return await openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE usuarios (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nombre TEXT NOT NULL,
            correo TEXT NOT NULL
          )
        ''');
        await _createProfileTable(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await _createProfileTable(db);
        }
      },
    );
  }

  static Future<void> _createProfileTable(DatabaseExecutor db) {
    return db.execute('''
      CREATE TABLE perfiles (
        firebase_uid TEXT PRIMARY KEY NOT NULL,
        nombre TEXT NOT NULL,
        nombre_usuario TEXT NOT NULL,
        sobre_mi TEXT NOT NULL DEFAULT '',
        foto_path TEXT
      )
    ''');
  }
}
