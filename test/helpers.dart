import 'dart:convert';

import 'package:my_shopping_list/data/app_state.dart';
import 'package:my_shopping_list/data/storage.dart';

class MemoryStorage implements Storage {
  MemoryStorage([this.data]);

  Map<String, dynamic>? data;
  bool failing = false;

  @override
  Future<Map<String, dynamic>?> read() async => data;

  @override
  Future<void> write(Map<String, dynamic> value) async {
    if (failing) throw Exception('disque plein');
    // Aller-retour JSON, comme avec un vrai fichier.
    data = jsonDecode(jsonEncode(value)) as Map<String, dynamic>;
  }
}

const catalog = '[{"name":"E.Leclerc"},{"name":"Intermarché"},{"name":"Lidl"}]';

Future<AppState> loadState([MemoryStorage? storage, String json = catalog]) =>
    AppState.load(storage: storage ?? MemoryStorage(), catalogJson: json);
