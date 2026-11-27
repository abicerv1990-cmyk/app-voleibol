import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'jugador.dart';
import 'base_datos.dart';

const List<String> acciones = [
  'Ataque',
  'Bloqueo',
  'Ace',
  'Recepción',
  'Error',
];

// Guarda los jugadores y sus estadísticas en SQLite;
// las pantallas se actualizan solas
class Datos extends ChangeNotifier {
  final List<Jugador> jugadores = [];
  final Map<Jugador, Map<String, int>> _stats = {};

  // Lee todo de la base de datos al abrir la app
  Future<void> cargar() async {
    final db = await BaseDatos.db;
    jugadores.clear();
    _stats.clear();

    final filas = await db.query('jugadores', orderBy: 'id');
    for (final f in filas) {
      jugadores.add(Jugador(
        id: f['id'] as int,
        nombre: f['nombre'] as String,
        numero: f['numero'] as int,
        posicion: f['posicion'] as String,
      ));
    }

    final porId = {for (final j in jugadores) j.id!: j};
    final stats = await db.query('estadisticas');
    for (final s in stats) {
      final j = porId[s['jugador_id'] as int];
      if (j == null) continue;
      _stats.putIfAbsent(j, () => {})[s['accion'] as String] =
          s['cantidad'] as int;
    }
    notifyListeners();
  }

  Future<void> agregarJugador(Jugador j) async {
    final db = await BaseDatos.db;
    j.id = await db.insert('jugadores', {
      'nombre': j.nombre,
      'numero': j.numero,
      'posicion': j.posicion,
    });
    jugadores.add(j);
    notifyListeners();
  }

  Future<void> eliminarJugador(Jugador j) async {
    final db = await BaseDatos.db;
    await db.delete('estadisticas', where: 'jugador_id = ?', whereArgs: [j.id]);
    await db.delete('jugadores', where: 'id = ?', whereArgs: [j.id]);
    jugadores.remove(j);
    _stats.remove(j);
    notifyListeners();
  }

  Future<void> registrar(Jugador j, String accion, int cambio) async {
    final mapa = _stats.putIfAbsent(j, () => {});
    final nuevo = (mapa[accion] ?? 0) + cambio;
    mapa[accion] = nuevo < 0 ? 0 : nuevo;
    notifyListeners();

    final db = await BaseDatos.db;
    await db.insert(
      'estadisticas',
      {'jugador_id': j.id, 'accion': accion, 'cantidad': mapa[accion]},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  int cantidad(Jugador j, String accion) => _stats[j]?[accion] ?? 0;

  int totalPorPosicion(String posicion, String accion) {
    int total = 0;
    for (final j in jugadores) {
      if (j.posicion == posicion) total += cantidad(j, accion);
    }
    return total;
  }
}

final datos = Datos();