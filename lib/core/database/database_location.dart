import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

const databaseName = 'pos_colombia';

/// Archivo SQLite de la app (misma ruta que usaba Drift por defecto).
Future<File> databaseFile() async {
  final dir = await getApplicationDocumentsDirectory();
  return File(p.join(dir.path, '$databaseName.sqlite'));
}
