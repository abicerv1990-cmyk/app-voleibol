import 'package:sqflite/sqflite.dart';
import 'base_datos.dart';
import 'entrenamiento.dart';

class RepoSesiones {
  // Lee las sesiones; si no hay ninguna, carga el plan base
  static Future<List<Sesion>> cargar() async {
    final db = await BaseDatos.db;
    var filas = await db.query('sesiones', orderBy: 'fecha');
    if (filas.isEmpty) {
      await _sembrarPlanBase(db);
      filas = await db.query('sesiones', orderBy: 'fecha');
    }
    return filas
        .map((f) => Sesion(
              id: f['id'] as int,
              objetivo: f['objetivo'] as String,
              ejercicios: f['ejercicios'] as String,
              fecha: DateTime.parse(f['fecha'] as String),
              duracionMin: f['duracion_min'] as int,
              completada: (f['completada'] as int) == 1,
            ))
        .toList();
  }

  static Future<void> agregar(Sesion s) async {
    final db = await BaseDatos.db;
    s.id = await db.insert('sesiones', {
      'objetivo': s.objetivo,
      'ejercicios': s.ejercicios,
      'fecha': s.fecha.toIso8601String(),
      'duracion_min': s.duracionMin,
      'completada': s.completada ? 1 : 0,
    });
  }

  static Future<void> actualizarCompletada(Sesion s) async {
    final db = await BaseDatos.db;
    await db.update(
      'sesiones',
      {'completada': s.completada ? 1 : 0},
      where: 'id = ?',
      whereArgs: [s.id],
    );
  }

  static Future<void> borrar(Sesion s) async {
    final db = await BaseDatos.db;
    await db.delete('sesiones', where: 'id = ?', whereArgs: [s.id]);
  }

  // Plan de entrenamiento base que verá cualquiera que instale la app
  static Future<void> _sembrarPlanBase(Database db) async {
    final ahora = DateTime.now();
    final hoy = DateTime(ahora.year, ahora.month, ahora.day);
    final plan = [
      {
        'objetivo': 'Fundamentos y calentamiento',
        'ejercicios':
            'Calentamiento articular, pases de antebrazos y dedos en parejas, saque flotante',
        'dias': 1,
        'min': 90,
      },
      {
        'objetivo': 'Saque y recepción',
        'ejercicios':
            'Saques a zonas, recepción en parejas, recepción y ataque en cadena',
        'dias': 3,
        'min': 90,
      },
      {
        'objetivo': 'Ataque y acomodo',
        'ejercicios':
            'Aproximación y salto de remate, acomodo a las esquinas, ataque en cadena',
        'dias': 5,
        'min': 100,
      },
      {
        'objetivo': 'Bloqueo y defensa',
        'ejercicios':
            'Bloqueo en red, defensa de campo, transición defensa-ataque',
        'dias': 7,
        'min': 120,
      },
    ];
    for (final p in plan) {
      await db.insert('sesiones', {
        'objetivo': p['objetivo'],
        'ejercicios': p['ejercicios'],
        'fecha': hoy.add(Duration(days: p['dias'] as int)).toIso8601String(),
        'duracion_min': p['min'],
        'completada': 0,
      });
    }
  }
}