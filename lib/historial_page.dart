import 'package:flutter/material.dart';
import 'exportador.dart';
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

  // Exporta la base de datos como .db o como Excel y la comparte
  Future<void> _exportar(String tipo) async {
    try {
      if (tipo == 'excel') {
        await Exportador.compartirExcel();
      } else {
        await Exportador.compartirBaseDatos();
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo exportar: $e')),
      );
    }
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

  // Formulario para registrar un partido nuevo o editar uno del historial
  void _formularioPartido({PartidoGuardado? editar}) {
    final editando = editar != null;
    final aCtrl = TextEditingController(text: editar?.equipoA ?? '');
    final bCtrl = TextEditingController(text: editar?.equipoB ?? '');
    final setsACtrl = TextEditingController(text: editar?.setsA.toString() ?? '');
    final setsBCtrl = TextEditingController(text: editar?.setsB.toString() ?? '');
    final marcadoresCtrl =
        TextEditingController(text: editar?.sets.join(', ') ?? '');
    DateTime fechaSel =
        editar != null ? DateTime.parse(editar.fecha) : DateTime(2026, 11, 19);
    String? error;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(editando ? 'Editar partido' : 'Registrar partido'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: aCtrl,
                      textCapitalization: TextCapitalization.words,
                      decoration: InputDecoration(
                          labelText: editando ? 'Equipo A' : 'Equipo local'),
                    ),
                    TextField(
                      controller: bCtrl,
                      textCapitalization: TextCapitalization.words,
                      decoration: InputDecoration(
                          labelText:
                              editando ? 'Equipo B' : 'Equipo visitante'),
                    ),
                    TextField(
                      controller: setsACtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                          labelText:
                              editando ? 'Sets del equipo A' : 'Sets del local'),
                    ),
                    TextField(
                      controller: setsBCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                          labelText: editando
                              ? 'Sets del equipo B'
                              : 'Sets del visitante'),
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
                    if (error != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Text(
                          error!,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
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
                      setDialogState(() => error =
                          'Revisa los equipos y los sets (no puede haber empate).');
                      return;
                    }
                    final sets = marcadoresCtrl.text
                        .split(',')
                        .map((s) => s.trim())
                        .where((s) => s.isNotEmpty)
                        .toList();
                    if (sets.isNotEmpty && sets.length != sa + sb) {
                      setDialogState(() => error =
                          'Con ${sa + sb} sets jugados debe haber ${sa + sb} marcadores (usa ?-? si falta alguno).');
                      return;
                    }
                    // Al editar se conserva quién fue el local
                    final local = (editar != null && editar.local == editar.equipoB)
                        ? b
                        : a;
                    if (editar == null) {
                      await RepoPartidos.guardarPartido(
                        fecha: fechaSel,
                        equipoA: a,
                        equipoB: b,
                        local: local,
                        setsA: sa,
                        setsB: sb,
                        sets: sets,
                      );
                    } else {
                      await RepoPartidos.actualizarPartido(
                        id: editar.id,
                        fecha: fechaSel,
                        equipoA: a,
                        equipoB: b,
                        local: local,
                        setsA: sa,
                        setsB: sb,
                        sets: sets,
                      );
                    }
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
            onTap: () => _formularioPartido(editar: p),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit_outlined),
                  tooltip: 'Editar partido',
                  onPressed: () => _formularioPartido(editar: p),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  tooltip: 'Borrar partido',
                  onPressed: () => _confirmarBorrar(p),
                ),
              ],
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
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.share),
            tooltip: 'Exportar base de datos',
            onSelected: _exportar,
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 'excel',
                child: ListTile(
                  leading: Icon(Icons.table_chart),
                  title: Text('Exportar a Excel (.xlsx)'),
                ),
              ),
              PopupMenuItem(
                value: 'db',
                child: ListTile(
                  leading: Icon(Icons.storage),
                  title: Text('Exportar base de datos (.db)'),
                ),
              ),
            ],
          ),
        ],
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
        ),
      ),
      body: _contenido(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _formularioPartido(),
        icon: const Icon(Icons.add),
        label: const Text('Registrar partido'),
      ),
    );
  }
}