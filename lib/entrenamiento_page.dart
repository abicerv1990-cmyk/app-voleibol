import 'package:flutter/material.dart';
import 'entrenamiento.dart';

class EntrenamientoPage extends StatefulWidget {
  const EntrenamientoPage({super.key});

  @override
  State<EntrenamientoPage> createState() => _EntrenamientoPageState();
}

class _EntrenamientoPageState extends State<EntrenamientoPage> {
  final List<Sesion> sesiones = [
    Sesion(
      objetivo: 'Saque y recepción',
      ejercicios: 'Saques a zonas, recepción en parejas, ataque en cadena',
      fecha: DateTime.now().add(const Duration(days: 1)),
      duracionMin: 90,
    ),
    Sesion(
      objetivo: 'Bloqueo y defensa',
      ejercicios: 'Bloqueo en red, defensa de campo, transición',
      fecha: DateTime.now().add(const Duration(days: 3)),
      duracionMin: 120,
    ),
  ];

  String _formatoFecha(DateTime f) {
    final d = f.day.toString().padLeft(2, '0');
    final m = f.month.toString().padLeft(2, '0');
    return '$d/$m/${f.year}';
  }

  void _agregarSesion() {
    final objetivoCtrl = TextEditingController();
    final ejerciciosCtrl = TextEditingController();
    final duracionCtrl = TextEditingController(text: '90');
    DateTime fechaSel = DateTime.now();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Nueva sesión'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: objetivoCtrl,
                      decoration: const InputDecoration(labelText: 'Objetivo'),
                    ),
                    TextField(
                      controller: ejerciciosCtrl,
                      maxLines: 3,
                      decoration: const InputDecoration(labelText: 'Ejercicios'),
                    ),
                    TextField(
                      controller: duracionCtrl,
                      keyboardType: TextInputType.number,
                      decoration:
                          const InputDecoration(labelText: 'Duración (min)'),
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
                  onPressed: () {
                    final duracion = int.tryParse(duracionCtrl.text);
                    if (objetivoCtrl.text.trim().isEmpty || duracion == null) {
                      return;
                    }
                    setState(() {
                      sesiones.add(Sesion(
                        objetivo: objetivoCtrl.text.trim(),
                        ejercicios: ejerciciosCtrl.text.trim(),
                        fecha: fechaSel,
                        duracionMin: duracion,
                      ));
                      sesiones.sort((a, b) => a.fecha.compareTo(b.fecha));
                    });
                    Navigator.pop(dialogContext);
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

  @overrideq
  Widget build(BuildContext context) {
    final hechas = sesiones.where((s) => s.completada).length;
    final progreso = sesiones.isEmpty ? 0.0 : hechas / sesiones.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Plan de entrenamiento'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Completadas: $hechas de ${sesiones.length}'),
                const SizedBox(height: 8),
                LinearProgressIndicator(value: progreso, minHeight: 8),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 90),
              itemCount: sesiones.length,
              itemBuilder: (context, i) {
                final s = sesiones[i];
                return Card(
                  clipBehavior: Clip.antiAlias,
                  child: ExpansionTile(
                    shape: const Border(),
                    collapsedShape: const Border(),
                    leading: Checkbox(
                      value: s.completada,
                      onChanged: (v) =>
                          setState(() => s.completada = v ?? false),
                    ),
                    title: Text(
                      s.objetivo,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        decoration:
                            s.completada ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    subtitle: Text(
                      '${_formatoFecha(s.fecha)} · ${s.duracionMin} min',
                    ),
                    expandedCrossAxisAlignment: CrossAxisAlignment.start,
                    childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    children: [
                      const Text(
                        'Ejercicios',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        s.ejercicios.isEmpty
                            ? 'Sin ejercicios registrados'
                            : s.ejercicios,
                      ),
                      const SizedBox(height: 12),
                      Text('Duración: ${s.duracionMin} minutos'),
                      Text(
                        'Estado: ${s.completada ? 'Completada' : 'Pendiente'}',
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: () =>
                              setState(() => sesiones.removeAt(i)),
                          icon: const Icon(Icons.delete_outline),
                          label: const Text('Eliminar sesión'),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _agregarSesion,
        icon: const Icon(Icons.add),
        label: const Text('Nueva sesión'),
      ),
    );
  }
}