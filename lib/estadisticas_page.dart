import 'package:flutter/material.dart';
import 'jugador.dart';
import 'datos.dart';

class EstadisticasPage extends StatefulWidget {
  const EstadisticasPage({super.key});

  @override
  State<EstadisticasPage> createState() => _EstadisticasPageState();
}

class _EstadisticasPageState extends State<EstadisticasPage> {
  Jugador? seleccionado;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: datos,
      builder: (context, _) {
        if (seleccionado != null && !datos.jugadores.contains(seleccionado)) {
          seleccionado = null;
        }
        return DefaultTabController(
          length: 2,
          child: Scaffold(
            appBar: AppBar(
              title: const Text('Estadísticas'),
              bottom: const TabBar(
                tabs: [
                  Tab(text: 'Registrar'),
                  Tab(text: 'Por posición'),
                ],
              ),
            ),
            body: TabBarView(
              children: [
                _pestanaRegistrar(),
                _pestanaPorPosicion(),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _pestanaRegistrar() {
    if (datos.jugadores.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Primero agrega jugadores en la pestaña Jugadores',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    final j = seleccionado;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        DropdownButtonFormField<Jugador>(
          key: ValueKey(seleccionado),
          initialValue: seleccionado,
          isExpanded: true,
          decoration: const InputDecoration(
            labelText: 'Jugador',
            border: OutlineInputBorder(),
          ),
          items: datos.jugadores
              .map((x) => DropdownMenuItem(
                    value: x,
                    child: Text(
                      '${x.numero} - ${x.nombre} (${x.posicion})',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ))
              .toList(),
          onChanged: (x) => setState(() => seleccionado = x),
        ),
        const SizedBox(height: 16),
        if (j == null)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(
              child: Text('Elige un jugador para registrar sus acciones'),
            ),
          )
        else
          ...acciones.map(
            (a) => Card(
              child: ListTile(
                title: Text(a, style: const TextStyle(fontSize: 18)),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.remove_circle_outline),
                      onPressed: () => datos.registrar(j, a, -1),
                    ),
                    Text(
                      '${datos.cantidad(j, a)}',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add_circle),
                      onPressed: () => datos.registrar(j, a, 1),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _pestanaPorPosicion() {
    return ListView(
      padding: const EdgeInsets.all(12),
      children: posiciones.map((p) {
        final cant = datos.jugadores.where((j) => j.posicion == p).length;
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        p,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Text(cant == 1 ? '1 jugador' : '$cant jugadores'),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: acciones
                      .map((a) => _cajaDato(a, datos.totalPorPosicion(p, a)))
                      .toList(),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _cajaDato(String accion, int valor) {
    return Container(
      width: 90,
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            '$valor',
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          Text(accion, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }
}