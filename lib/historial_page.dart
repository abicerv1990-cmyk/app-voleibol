import 'package:flutter/material.dart';
import 'partidos_repo.dart';

class HistorialPage extends StatefulWidget {
  const HistorialPage({super.key});

  @override
  State<HistorialPage> createState() => _HistorialPageState();
}

class _HistorialPageState extends State<HistorialPage> {
  List<PartidoGuardado> partidos = [];
  bool cargando = true;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    final lista = await RepoPartidos.listarPartidos();
    if (!mounted) return;
    setState(() {
      partidos = lista;
      cargando = false;
    });
  }

  String _formatoFecha(DateTime f) {
    final d = f.day.toString().padLeft(2, '0');
    final m = f.month.toString().padLeft(2, '0');
    return '$d/$m/${f.year}';
  }

  void _confirmarBorrar(PartidoGuardado p) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('¿Borrar este partido?'),
        content: Text('${p.equipoA} vs ${p.equipoB}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () async {
              await RepoPartidos.borrarPartido(p.id);
              if (dialogContext.mounted) Navigator.pop(dialogContext);
              await _cargar();
            },
            child: const Text('Borrar'),
          ),
        ],
      ),
    );
  }

  // Para registrar un partido que ya se jugó (marcadores opcionales)
  void _agregarManual() {
    final aCtrl = TextEditingController();
    final bCtrl = TextEditingController();
    final setsACtrl = TextEditingController();
    final setsBCtrl = TextEditingController();
    final marcadoresCtrl = TextEditingController();
    DateTime fechaSel = DateTime(2026, 11, 19);

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Registrar partido'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: aCtrl,
                      textCapitalization: TextCapitalization.words,
                      decoration:
                          const InputDecoration(labelText: 'Equipo local'),
                    ),
                    TextField(
                      controller: bCtrl,
                      textCapitalization: TextCapitalization.words,
                      decoration:
                          const InputDecoration(labelText: 'Equipo visitante'),
                    ),
                    TextField(
                      controller: setsACtrl,
                      keyboardType: TextInputType.number,
                      decoration:
                          const InputDecoration(labelText: 'Sets del local'),
                    ),
                    TextField(
                      controller: setsBCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                          labelText: 'Sets del visitante'),
                    ),
                    TextField(
                      controller: marcadoresCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Marcadores de los sets (opcional)',
                        hintText: '25-20, 22-25, ?-?',
                        helperText: 'Usa ?-? si no tienes ese marcador',
                      ),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () async {
                        final elegida = await showDatePicker(
                          context: context,
                          initialDate: fechaSel,
                          firstDate: DateTime(2024),
                          lastDate: DateTime(2030),
                        );
                        if (elegida != null) {
                          setDialogState(() => fechaSel = elegida);
                        }
                      },
                      icon: const Icon(Icons.calendar_today),
                      label: Text('Fecha: ${_formatoFecha(fechaSel)}'),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancelar'),
                ),
                FilledButton(
                  onPressed: () async {
                    final a = aCtrl.text.trim();
                    final b = bCtrl.text.trim();
                    final sa = int.tryParse(setsACtrl.text.trim());
                    final sb = int.tryParse(setsBCtrl.text.trim());
                    if (a.isEmpty ||
                        b.isEmpty ||
                        sa == null ||
                        sb == null ||
                        sa == sb) {
                      return;
                    }
                    final sets = marcadoresCtrl.text
                        .split(',')
                        .map((s) => s.trim())
                        .where((s) => s.isNotEmpty)
                        .toList();
                    await RepoPartidos.guardarPartido(
                      fecha: fechaSel,
                      equipoA: a,
                      equipoB: b,
                      local: a,
                      setsA: sa,
                      setsB: sb,
                      sets: sets,
                    );
                    if (dialogContext.mounted) Navigator.pop(dialogContext);
                    await _cargar();
                  },
                  child: const Text('Guardar'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _contenido() {
    if (cargando) {
      return const Center(child: CircularProgressIndicator());
    }
    if (partidos.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Aún no hay partidos guardados.\nLos partidos que terminen en el marcador se guardan solos.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 90),
      itemCount: partidos.length,
      itemBuilder: (context, i) {
        final p = partidos[i];
        final marcadores = p.sets.isEmpty ? 'Sin marcadores' : p.sets.join('  |  ');
        return Card(
          child: ListTile(
            title: Text(
              '${p.equipoA}  ${p.setsA} - ${p.setsB}  ${p.equipoB}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              '${_formatoFecha(DateTime.parse(p.fecha))} · Ganó ${p.ganador}\nSets: $marcadores',
            ),
            isThreeLine: true,
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _confirmarBorrar(p),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Historial de partidos'),
        backgroundColor: Colors.orange.shade700,
        foregroundColor: Colors.white,
        centerTitle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
        ),
      ),
      body: _contenido(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _agregarManual,
        icon: const Icon(Icons.add),
        label: const Text('Registrar partido'),
      ),
    );
  }
}