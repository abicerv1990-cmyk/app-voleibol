import 'dart:io';
import 'package:excel/excel.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sqflite/sqflite.dart';
import 'base_datos.dart';

// Exporta los datos de la app: archivo de base de datos (.db) o Excel (.xlsx)
class Exportador {
  static const _tablas = [
    'partidos',
    'sets_partido',
    'jugadores',
    'estadisticas',
    'sesiones',
  ];

  // Comparte una copia del archivo SQLite (voleibol.db)
  static Future<void> compartirBaseDatos() async {
    final origen = path.join(await getDatabasesPath(), 'voleibol.db');
    final tmp = await getTemporaryDirectory();
    final destino = path.join(tmp.path, 'voleystats.db');
    await File(origen).copy(destino);
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(destino)],
        text: 'Base de datos de VoleyStats',
      ),
    );
  }

  // Genera un Excel con una hoja por tabla y lo comparte
  static Future<void> compartirExcel() async {
    final db = await BaseDatos.db;
    final excel = Excel.createExcel();

    for (final tabla in _tablas) {
      final filas = await db.query(tabla);
      final hoja = excel[tabla];

      if (filas.isEmpty) {
        final info = await db.rawQuery('PRAGMA table_info($tabla)');
        hoja.appendRow(
          info.map((c) => TextCellValue(c['name'].toString())).toList(),
        );
        continue;
      }

      final columnas = filas.first.keys.toList();
      hoja.appendRow(columnas.map((c) => TextCellValue(c)).toList());

      for (final fila in filas) {
        hoja.appendRow(columnas.map((c) => _celda(c, fila[c])).toList());
      }
    }

    // Quita la hoja vacía que Excel crea por defecto
    excel.delete('Sheet1');

    final bytes = excel.save();
    if (bytes == null) throw Exception('No se pudo generar el Excel');

    final tmp = await getTemporaryDirectory();
    final destino = path.join(tmp.path, 'voleystats_base_de_datos.xlsx');
    await File(destino).writeAsBytes(bytes);
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(destino)],
        text: 'Base de datos de VoleyStats (Excel)',
      ),
    );
  }

  static CellValue? _celda(String columna, Object? valor) {
    if (valor == null) return null;
    if (columna == 'fecha') {
      final f = DateTime.tryParse(valor.toString());
      if (f != null) {
        final d = f.day.toString().padLeft(2, '0');
        final m = f.month.toString().padLeft(2, '0');
        return TextCellValue('$d/$m/${f.year}');
      }
    }
    if (valor is int) return IntCellValue(valor);
    if (valor is double) return DoubleCellValue(valor);
    return TextCellValue(valor.toString());
  }
}