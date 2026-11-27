import 'package:flutter/material.dart';
import 'partidos_repo.dart';
import 'historial_page.dart';

class MarcadorPage extends StatefulWidget {
  const MarcadorPage({super.key});

  @override
  State<MarcadorPage> createState() => _MarcadorPageState();
}

class _MarcadorPageState extends State<MarcadorPage> {
  String nombreA = 'Equipo A';
  String nombreB = 'Equipo B';
  bool localEsA = true;

  int puntosA = 0;
  int puntosB = 0;
  int setsA = 0;
  int setsB = 0;
  int setActual = 1;
  int ganador = 0; // 0 = nadie, 1 = equipo A, 2 = equipo B
  int mejorDe = 5; // 3 o 5 sets
  List<String> historial = []; // marcadores de los sets ya terminados
  bool guardado = false; // el partido terminado ya está en el historial

  int get setsParaGanar => mejorDe == 3 ? 2 : 3;
  // El set decisivo se juega a 15; los demás a 25
  int get puntosParaGanar => setActual == mejorDe ? 15 : 25;
  bool get empezado => puntosA + puntosB + setsA + setsB > 0;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  // Recupera el partido en curso guardado en SQLite
  Future<void> _cargar() async {
    final f = await RepoPartidos.cargarMarcador();
    if (f == null || !mounted) return;
    setState(() {
      nombreA = f['nombre_a'] as String;
      nombreB = f['nombre_b'] as String;
      localEsA = (f['local_es_a'] as int) == 1;
      puntosA = f['puntos_a'] as int;
      puntosB = f['puntos_b'] as int;
      setsA = f['sets_a'] as int;
      setsB = f['sets_b'] as int;
      setActual = f['set_actual'] as int;
      ganador = f['ganador'] as int;
      mejorDe = f['mejor_de'] as int;
      final h = f['historial'] as String;
      historial = h.isEmpty ? [] : h.split(',');
      guardado = (f['guardado'] as int) == 1;
    });
  }

  Future<void> _guardarEstado() async {
    await RepoPartidos.guardarMarcador({
      'nombre_a': nombreA,
      'nombre_b': nombreB,
      'local_es_a': localEsA ? 1 : 0,
      'puntos_a': puntosA,
      'puntos_b': puntosB,
      'sets_a': setsA,
      'sets_b': setsB,
      'set_actual': setActual,
      'ganador': ganador,
      'mejor_de': mejorDe,
      'historial': historial.join(','),
      'guardado': guardado ? 1 : 0,
    });
  }

  // Aplica un cambio, lo guarda y, si el partido terminó, lo manda al historial
  Future<void> _cambiar(VoidCallback cambio) async {
    setState(cambio);
    if (ganador != 0 && !guardado) {
      guardado = true;
      await RepoPartidos.guardarPartido(
        fecha: DateTime.now(),
        equipoA: nombreA,
        equipoB: nombreB,
        local: localEsA ? nombreA : nombreB,
        setsA: setsA,
        setsB: setsB,
        sets: historial,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Partido guardado en el historial')),
        );
      }
    }
    await _guardarEstado();
  }

  void sumarPunto(bool equipoA) {
    if (ganador != 0) return;
    _cambiar(() {
      if (equipoA) {
        puntosA++;
      } else {
        puntosB++;
      }
      _revisarSet();
    });
  }

  void restarPunto(bool equipoA) {
    if (ganador != 0) return;
    _cambiar(() {
      if (equipoA && puntosA > 0) puntosA--;
      if (!equipoA && puntosB > 0) puntosB--;
    });
  }

  // Un set termina cuando alguien llega al mínimo y lleva 2 puntos de ventaja
  void _revisarSet() {
    final diferencia = (puntosA - puntosB).abs();
    final alguienLlego =
        puntosA >= puntosParaGanar || puntosB >= puntosParaGanar;

    if (alguienLlego && diferencia >= 2) {
      historial.add('$puntosA-$puntosB');
      if (puntosA > puntosB) {
        setsA++;
      } else {
        setsB++;
      }

      if (setsA == setsParaGanar) {
        ganador = 1;
      } else if (setsB == setsParaGanar) {
        ganador = 2;
      } else {
        setActual++;
      }
      puntosA = 0;
      puntosB = 0;
    }
  }

  // Reinicia el partido pero conserva los nombres, el local y el formato
  void _reiniciar() {
    _cambiar(() {
      puntosA = 0;
      puntosB = 0;
      setsA = 0;
      setsB = 0;
      setActual = 1;
      ganador = 0;
      historial = [];
      guardado = false;
    });
  }

  void _nuevoPartido() {
    final enCurso = empezado && ganador == 0;
    if (!enCurso) {
      _reiniciar();
      return;
    }
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('¿Empezar un partido nuevo?'),
        content: const Text('Se perderá el marcador del partido en curso.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              _reiniciar();
            },
            child: const Text('Sí, empezar'),
          ),
        ],
      ),
    );
  }

  void _cambiarNombre(bool esA) {
    final ctrl = TextEditingController(text: esA ? nombreA : nombreB);
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Nombre del equipo'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: 'Nombre'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              final nuevo = ctrl.text.trim();
              if (nuevo.isNotEmpty) {
                _cambiar(() {
                  if (esA) {
                    nombreA = nuevo;
                  } else {
                    nombreB = nuevo;
                  }
                });
              }
              Navigator.pop(dialogContext);
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final nombreGanador = ganador == 1 ? nombreA : nombreB;
    final nombreLocal = localEsA ? nombreA : nombreB;
    final resumenSets = historial.join('  |  ');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Marcador de voleibol'),
        actions: [
          IconButton(
            tooltip: 'Historial de partidos',
            icon: const Icon(Icons.history),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const HistorialPage()),
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              'Set $setActual',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            Text('Se juega a $puntosParaGanar puntos (diferencia de 2)'),
            Text('Local: $nombreLocal'),
            if (historial.isNotEmpty) Text('Sets jugados: $resumenSets'),
            const SizedBox(height: 8),
            SegmentedButton<int>(
              segments: const <ButtonSegment<int>>[
                ButtonSegment(value: 3, label: Text('Mejor de 3')),
                ButtonSegment(value: 5, label: Text('Mejor de 5')),
              ],
              selected: {mejorDe},
              onSelectionChanged: empezado
                  ? null
                  : (s) => _cambiar(() => mejorDe = s.first),
            ),
            const SizedBox(height: 8),
            if (ganador != 0)
              Text(
                '¡Ganó $nombreGanador!',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
            const SizedBox(height: 8),
            Expanded(
              child: Row(
                children: [
                  Expanded(child: _tarjetaEquipo(nombreA, puntosA, setsA, true)),
                  const SizedBox(width: 12),
                  Expanded(child: _tarjetaEquipo(nombreB, puntosB, setsB, false)),
                ],
              ),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _nuevoPartido,
              icon: const Icon(Icons.refresh),
              label: const Text('Nuevo partido'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tarjetaEquipo(String nombre, int puntos, int sets, bool esA) {
    final esLocal = localEsA == esA;
    return Card(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ChoiceChip(
                label: Text(esLocal ? 'Local' : 'Visitante'),
                selected: esLocal,
                onSelected: (_) => _cambiar(() => localEsA = esA),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      nombre,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.edit, size: 18),
                    onPressed: () => _cambiarNombre(esA),
                  ),
                ],
              ),
              Text('Sets: $sets', style: const TextStyle(fontSize: 18)),
              const SizedBox(height: 8),
              Text(
                '$puntos',
                style: const TextStyle(fontSize: 56, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: () => sumarPunto(esA),
                child: const Text('+1'),
              ),
              TextButton(
                onPressed: () => restarPunto(esA),
                child: const Text('-1'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}