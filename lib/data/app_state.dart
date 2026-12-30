import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../models/shopping_list.dart';
import '../models/store.dart';
import '../utils/text.dart';
import 'storage.dart';

enum AddItemResult { added, duplicate, empty }

/// État de l'application : seule porte d'entrée pour lire et modifier les
/// données. Chaque modification est notifiée puis sauvegardée.
class AppState extends ChangeNotifier {
  AppState._(this._storage);

  /// Charge la sauvegarde et la fusionne avec le catalogue embarqué.
  ///
  /// Le catalogue ([catalogJson]) fait foi à chaque démarrage : livrer un
  /// nouveau fichier JSON suffit à mettre à jour les magasins. Une enseigne
  /// retirée du catalogue reste connue tant qu'une liste l'utilise, mais n'est
  /// plus proposée.
  static Future<AppState> load({
    required Storage storage,
    required String catalogJson,
  }) async {
    final state = AppState._(storage);
    state._catalog = [
      for (final entry in jsonDecode(catalogJson) as List)
        Store.fromJson(entry as Map<String, dynamic>),
    ];

    final data = await storage.read();
    if (data != null) {
      state._lists = [
        for (final list in data['lists'] as List? ?? const [])
          ShoppingList.fromJson(list as Map<String, dynamic>),
      ];
      state._history = (data['history'] as List? ?? const []).cast<String>();
      for (final entry in data['stores'] as List? ?? const []) {
        final store = Store.fromJson(entry as Map<String, dynamic>);
        state._storesById[store.id] = store;
      }
    }
    for (final store in state._catalog) {
      state._storesById[store.id] = store;
    }
    final used = {for (final list in state._lists) ...list.storeIds};
    final current = {for (final store in state._catalog) store.id};
    state._storesById.removeWhere(
      (id, _) => !current.contains(id) && !used.contains(id),
    );
    await state._save();
    return state;
  }

  final Storage _storage;
  List<Store> _catalog = [];
  final Map<String, Store> _storesById = {};
  List<ShoppingList> _lists = [];

  /// Libellés déjà saisis, du plus récent au plus ancien, sans doublon.
  List<String> _history = [];
  int _idSequence = 0;

  /// Vrai si la dernière sauvegarde a échoué.
  bool get saveFailed => _saveFailed;
  bool _saveFailed = false;

  List<ShoppingList> get lists => List.unmodifiable(_lists);

  ShoppingList? listById(String id) =>
      _lists.where((list) => list.id == id).firstOrNull;

  List<Store> storesByIds(Iterable<String> ids) => [
    for (final id in ids) ?_storesById[id],
  ];

  /// Magasins proposés à la saisie, hors [excluding].
  List<Store> searchStores(
    String query, {
    Iterable<String> excluding = const [],
  }) {
    final key = normalize(query);
    return [
      for (final store in _catalog)
        if (!excluding.contains(store.id) &&
            normalize(store.name).contains(key))
          store,
    ];
  }

  ShoppingList createList(String title, List<String> storeIds) {
    final list = ShoppingList(
      id: _newId(),
      title: cleanText(title),
      storeIds: List.of(storeIds),
    );
    _lists = [list, ..._lists];
    _commit();
    return list;
  }

  void updateList(String id, {String? title, List<String>? storeIds}) =>
      _replaceList(
        id,
        (list) => list.copyWith(
          title: title == null ? null : cleanText(title),
          storeIds: storeIds == null ? null : List.of(storeIds),
        ),
      );

  void deleteList(String id) {
    _lists = _lists.where((list) => list.id != id).toList();
    _commit();
  }

  /// Ajoute un élément, sauf s'il est déjà présent (coché ou non), sans tenir
  /// compte de la casse, des accents ni des espaces superflus.
  AddItemResult addItem(String listId, String input) {
    final label = cleanText(input);
    final list = listById(listId);
    if (label.isEmpty || list == null) return AddItemResult.empty;

    final key = normalize(label);
    if (list.items.any((item) => normalize(item.label) == key)) {
      return AddItemResult.duplicate;
    }
    _history = [label, ..._history.where((entry) => normalize(entry) != key)];
    _replaceList(
      listId,
      (list) => list.copyWith(
        items: [
          ...list.items,
          ShoppingItem(id: _newId(), label: label),
        ],
      ),
    );
    return AddItemResult.added;
  }

  void setItemChecked(String listId, String itemId, bool checked) =>
      _replaceList(
        listId,
        (list) => list.copyWith(
          items: [
            for (final item in list.items)
              item.id == itemId ? item.copyWith(checked: checked) : item,
          ],
        ),
      );

  void removeItem(String listId, String itemId) => _replaceList(
    listId,
    (list) => list.copyWith(
      items: list.items.where((item) => item.id != itemId).toList(),
    ),
  );

  /// Éléments déjà saisis (toutes listes confondues) commençant par [input] et
  /// absents de la liste courante.
  List<String> suggestItems(String listId, String input, {int limit = 6}) {
    final key = normalize(input);
    if (key.isEmpty) return const [];
    final present = {
      for (final item in listById(listId)?.items ?? const <ShoppingItem>[])
        normalize(item.label),
    };
    return _history
        .where((entry) {
          final candidate = normalize(entry);
          return candidate.startsWith(key) && !present.contains(candidate);
        })
        .take(limit)
        .toList();
  }

  void _replaceList(String id, ShoppingList Function(ShoppingList) update) {
    _lists = [for (final list in _lists) list.id == id ? update(list) : list];
    _commit();
  }

  String _newId() =>
      '${DateTime.now().microsecondsSinceEpoch}-${_idSequence++}';

  void _commit() {
    notifyListeners();
    _save();
  }

  Future<void> _save() async {
    var failed = false;
    try {
      await _storage.write({
        'stores': [for (final store in _storesById.values) store.toJson()],
        'lists': [for (final list in _lists) list.toJson()],
        'history': _history,
      });
    } on Exception catch (error) {
      debugPrint('Échec de la sauvegarde : $error');
      failed = true;
    }
    if (failed != _saveFailed) {
      _saveFailed = failed;
      notifyListeners();
    }
  }
}
