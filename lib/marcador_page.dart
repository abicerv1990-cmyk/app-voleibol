import 'package:flutter/material.dart';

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

  int get puntosParaGanar => setActual == 5 ? 15 : 25;

  void sumarPunto(bool equipoA) {
    if (ganador != 0) return;
    setState(() {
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
    setState(() {
      if (equipoA && puntosA > 0) puntosA--;
      if (!equipoA && puntosB > 0) puntosB--;
    });
  }

  void _revisarSet() {
    final diferencia = (puntosA - puntosB).abs();
    final alguienLlego =
        puntosA >= puntosParaGanar || puntosB >= puntosParaGanar;

    if (alguienLlego && diferencia >= 2) {
      if (puntosA > puntosB) {
        setsA++;
      } else {
        setsB++;
      }

      if (setsA == 3) {
        ganador = 1;
      } else if (setsB == 3) {
        ganador = 2;
      } else {
        setActual++;
      }
      puntosA = 0;
      puntosB = 0;
    }
  }

  // Reinicia el partido pero conserva los nombres y el local
  void reiniciar() {
    setState(() {
      puntosA = 0;
      puntosB = 0;
      setsA = 0;
      setsB = 0;
      setActual = 1;
      ganador = 0;
    });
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
                setState(() {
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

    return Scaffold(
      appBar: AppBar(
        title: const Text('Marcador de voleibol'),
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
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: reiniciar,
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
                onSelected: (_) => setState(() => localEsA = esA),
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
                style: const TextStyle(fontSize: 72, fontWeight: FontWeight.bold),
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