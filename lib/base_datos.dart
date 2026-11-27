import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

// Abre (o crea) la base de datos SQLite que vive dentro del celular
class BaseDatos {
  static Database? _db;

  static Future<Database> get db async {
    if (_db != null) return _db!;
    final ruta = join(await getDatabasesPath(), 'voleibol.db');
    _db = await openDatabase(
      ruta,
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE jugadores (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nombre TEXT NOT NULL,
            numero INTEGER NOT NULL,
            posicion TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE estadisticas (
            jugador_id INTEGER NOT NULL,
            accion TEXT NOT NULL,
            cantidad INTEGER NOT NULL DEFAULT 0,
            PRIMARY KEY (jugador_id, accion),
            FOREIGN KEY (jugador_id) REFERENCES jugadores (id) ON DELETE CASCADE
          )
        ''');
        await db.execute('''
          CREATE TABLE sesiones (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            objetivo TEXT NOT NULL,
            ejercicios TEXT NOT NULL,
            fecha TEXT NOT NULL,
            duracion_min INTEGER NOT NULL,
            completada INTEGER NOT NULL DEFAULT 0
          )
        ''');
        await db.execute('''
          CREATE TABLE partidos (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            fecha TEXT NOT NULL,
            equipo_a TEXT NOT NULL,
            equipo_b TEXT NOT NULL,
            local TEXT NOT NULL,
            sets_a INTEGER NOT NULL,
            sets_b INTEGER NOT NULL,
            ganador TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE sets_partido (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            partido_id INTEGER NOT NULL,
            numero INTEGER NOT NULL,
            puntos_a INTEGER,
            puntos_b INTEGER,
            FOREIGN KEY (partido_id) REFERENCES partidos (id) ON DELETE CASCADE
          )
        ''');
      },
    );
    return _db!;
  }
}