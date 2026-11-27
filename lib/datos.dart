import 'package:flutter/foundation.dart';
import 'jugador.dart';

const List<String> acciones = [
  'Ataque',
  'Bloqueo',
  'Ace',
  'Recepción',
  'Error',
];

// Guarda los jugadores y sus estadísticas; las pantallas se actualizan solas
class Datos extends ChangeNotifier {
  final List<Jugador> jugadores = [
  ];

  final Map<Jugador, Map<String, int>> _stats = {};

  void agregarJugador(Jugador j) {
    jugadores.add(j);
    notifyListeners();
  }

  void eliminarJugador(Jugador j) {
    jugadores.remove(j);
    _stats.remove(j);
    notifyListeners();
  }

  void registrar(Jugador j, String accion, int cambio) {
    final mapa = _stats.putIfAbsent(j, () => {});
    final nuevo = (mapa[accion] ?? 0) + cambio;
    mapa[accion] = nuevo < 0 ? 0 : nuevo;
    notifyListeners();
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