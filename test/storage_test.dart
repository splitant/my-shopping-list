import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:my_shopping_list/data/storage.dart';

void main() {
  late Directory dir;
  late FileStorage storage;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('shopping');
    storage = FileStorage(File('${dir.path}/sub/data.json'));
  });
  tearDown(() => dir.delete(recursive: true));

  test('écritures concurrentes : la dernière gagne', () async {
    expect(await storage.read(), isNull);
    await Future.wait([
      for (var i = 0; i < 20; i++) storage.write({'n': i}),
    ]);
    expect(await storage.read(), {'n': 19});
  });

  test('un fichier corrompu est mis de côté', () async {
    await storage.write({});
    await storage.file.writeAsString('{oups');
    expect(await storage.read(), isNull);
    final files = storage.file.parent.listSync().map((f) => f.path);
    expect(files.single, contains('.corrupt-'));
  });
}
