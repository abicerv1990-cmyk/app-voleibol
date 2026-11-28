import 'package:sqflite/sqflite.dart';
import 'base_datos.dart';

class PartidoGuardado {
  final int id;
  final String fecha;
  final String equipoA;
  final String equipoB;
  final String local;
  final int setsA;
  final int setsB;
  final String ganador;
  final List<String> sets;

  PartidoGuardado({
    required this.id,
    required this.fecha,
    required this.equipoA,
    required this.equipoB,
    required this.local,
    required this.setsA,
    required this.setsB,
    required this.ganador,
    required this.sets,
  });
}

class RepoPartidos {
  // ---- Marcador en curso ----
  static Future<Map<String, Object?>?> cargarMarcador() async {
    final db = await BaseDatos.db;
    final filas = await db.query('marcador_actual', where: 'id = 1');
    return filas.isEmpty ? null : filas.first;
  }

  static Future<void> guardarMarcador(Map<String, Object?> datos) async {
    final db = await BaseDatos.db;
    await db.insert(
      'marcador_actual',
      {...datos, 'id': 1},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // ---- Historial de partidos ----
  // sets: lista de textos como "25-20"; si no se conoce, "?-?"
  static Future<void> guardarPartido({
    required DateTime fecha,
    required String equipoA,
    required String equipoB,
    required String local,
    required int setsA,
    required int setsB,
    required List<String> sets,
  }) async {
    final db = await BaseDatos.db;
    final ganador = setsA > setsB ? equipoA : equipoB;
    await db.transaction((txn) async {
      final id = await txn.insert('partidos', {
        'fecha': fecha.toIso8601String(),
        'equipo_a': equipoA,
        'equipo_b': equipoB,
        'local': local,
        'sets_a': setsA,
        'sets_b': setsB,
        'ganador': ganador,
      });
      for (var i = 0; i < sets.length; i++) {
        final partes = sets[i].split('-');
        await txn.insert('sets_partido', {
          'partido_id': id,
          'numero': i + 1,
          'puntos_a': int.tryParse(partes[0].trim()),
          'puntos_b': partes.length > 1 ? int.tryParse(partes[1].trim()) : null,
        });
      }
    });
  }

  // Actualiza un partido ya guardado (y vuelve a escribir sus sets)
  static Future<void> actualizarPartido({
    required int id,
    required DateTime fecha,
    required String equipoA,
    required String equipoB,
    required String local,
    required int setsA,
    required int setsB,
    required List<String> sets,
  }) async {
    final db = await BaseDatos.db;
    final ganador = setsA > setsB ? equipoA : equipoB;
    await db.transaction((txn) async {
      await txn.update(
        'partidos',
        {
          'fecha': fecha.toIso8601String(),
          'equipo_a': equipoA,
          'equipo_b': equipoB,
          'local': local,
          'sets_a': setsA,
          'sets_b': setsB,
          'ganador': ganador,
        },
        where: 'id = ?',
        whereArgs: [id],
      );
      await txn.delete('sets_partido', where: 'partido_id = ?', whereArgs: [id]);
      for (var i = 0; i < sets.length; i++) {
        final partes = sets[i].split('-');
        await txn.insert('sets_partido', {
          'partido_id': id,
          'numero': i + 1,
          'puntos_a': int.tryParse(partes[0].trim()),
          'puntos_b': partes.length > 1 ? int.tryParse(partes[1].trim()) : null,
        });
      }
    });
  }

  static String _texto(Object? v) => v == null ? '?' : '$v';

  static Future<List<PartidoGuardado>> listarPartidos() async {
    final db = await BaseDatos.db;
    final filas = await db.query('partidos', orderBy: 'id DESC');
    final lista = <PartidoGuardado>[];
    for (final f in filas) {
      final sets = await db.query(
        'sets_partido',
        where: 'partido_id = ?',
        whereArgs: [f['id']],
        orderBy: 'numero',
      );
      lista.add(PartidoGuardado(
        id: f['id'] as int,
        fecha: f['fecha'] as String,
        equipoA: f['equipo_a'] as String,
        equipoB: f['equipo_b'] as String,
        local: f['local'] as String,
        setsA: f['sets_a'] as int,
        setsB: f['sets_b'] as int,
        ganador: f['ganador'] as String,
        sets: sets
            .map((s) => '${_texto(s['puntos_a'])}-${_texto(s['puntos_b'])}')
            .toList(),
      ));
    }
    return lista;
  }

  static Future<void> borrarPartido(int id) async {
    final db = await BaseDatos.db;
    await db.delete('sets_partido', where: 'partido_id = ?', whereArgs: [id]);
    await db.delete('partidos', where: 'id = ?', whereArgs: [id]);
  }
}