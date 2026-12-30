import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Persistance de l'état de l'application sous forme d'un document JSON.
abstract class Storage {
  Future<Map<String, dynamic>?> read();
  Future<void> write(Map<String, dynamic> data);
}

class FileStorage implements Storage {
  FileStorage(this.file);

  static Future<FileStorage> open() async {
    final dir = await getApplicationSupportDirectory();
    return FileStorage(File(p.join(dir.path, 'data.json')));
  }

  final File file;
  Future<void> _lastWrite = Future.value();

  @override
  Future<Map<String, dynamic>?> read() async {
    if (!await file.exists()) return null;
    try {
      return jsonDecode(await file.readAsString()) as Map<String, dynamic>;
    } on Object catch (error) {
      if (error is! FormatException && error is! TypeError) rethrow;
      // Fichier illisible : on le met de côté plutôt que de l'écraser.
      final stamp = DateTime.now().millisecondsSinceEpoch;
      await file.rename('${file.path}.corrupt-$stamp');
      return null;
    }
  }

  /// Les écritures sont sérialisées, et atomiques (fichier temporaire + rename)
  /// pour ne jamais laisser une sauvegarde tronquée.
  @override
  Future<void> write(Map<String, dynamic> data) {
    final content = jsonEncode(data);
    final result = _lastWrite.then((_) async {
      await file.parent.create(recursive: true);
      final tmp = File('${file.path}.tmp');
      await tmp.writeAsString(content, flush: true);
      await tmp.rename(file.path);
    });
    // Un échec est remonté à l'appelant mais ne bloque pas les suivantes.
    _lastWrite = result.catchError((_) {});
    return result;
  }
}
