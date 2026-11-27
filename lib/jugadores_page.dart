import 'package:flutter/material.dart';
import 'jugador.dart';
import 'datos.dart';

class JugadoresPage extends StatefulWidget {
  const JugadoresPage({super.key});

  @override
  State<JugadoresPage> createState() => _JugadoresPageState();
}

class _JugadoresPageState extends State<JugadoresPage> {
  void _agregarJugador() {
    final nombreCtrl = TextEditingController();
    final numeroCtrl = TextEditingController();
    String posicionSel = posiciones[0];

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Nuevo jugador'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nombreCtrl,
                decoration: const InputDecoration(labelText: 'Nombre'),
              ),
              TextField(
                controller: numeroCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Número'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: posicionSel,
                decoration: const InputDecoration(labelText: 'Posición'),
                items: posiciones
                    .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                    .toList(),
                onChanged: (valor) {
                  if (valor != null) posicionSel = valor;
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () {
                final numero = int.tryParse(numeroCtrl.text);
                if (nombreCtrl.text.trim().isEmpty || numero == null) return;
                datos.agregarJugador(Jugador(
                  nombre: nombreCtrl.text.trim(),
                  numero: numero,
                  posicion: posicionSel,
                ));
                Navigator.pop(dialogContext);
              },
              child: const Text('Guardar'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Jugadores'),
      ),
      body: ListenableBuilder(
        listenable: datos,
        builder: (context, _) {
                    if (datos.jugadores.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Aún no hay jugadores.\nAgrega el primero',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 90),
            itemCount: datos.jugadores.length,
            itemBuilder: (context, i) {
              final j = datos.jugadores[i];
              return Card(
                child: ListTile(
                  leading: CircleAvatar(child: Text('${j.numero}')),
                  title: Text(j.nombre),
                  subtitle: Text(j.posicion),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => datos.eliminarJugador(j),
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _agregarJugador,
        icon: const Icon(Icons.add),
        label: const Text('Agregar jugador'),
      ),
    );
  }
}