import 'package:flutter_test/flutter_test.dart';
import 'package:my_shopping_list/data/app_state.dart';

import 'helpers.dart';

void main() {
  group('éléments', () {
    test('refuse les doublons malgré casse, accents et espaces', () async {
      final state = await loadState();
      final id = state.createList('Semaine', []).id;
      expect(state.addItem(id, ' Crème  fraîche '), AddItemResult.added);
      expect(state.addItem(id, 'creme fraiche'), AddItemResult.duplicate);
      expect(state.addItem(id, '   '), AddItemResult.empty);
      expect(state.listById(id)!.items.single.label, 'Crème fraîche');
    });

    test('un élément coché compte aussi comme doublon', () async {
      final state = await loadState();
      final id = state.createList('Semaine', []).id;
      state.addItem(id, 'Lait');
      state.setItemChecked(id, state.listById(id)!.items.single.id, true);
      expect(state.addItem(id, 'lait'), AddItemResult.duplicate);
      expect(state.listById(id)!.items.single.checked, isTrue);
    });

    test('suggère par préfixe les saisies passées, hors liste', () async {
      final state = await loadState();
      final first = state.createList('A', []).id;
      for (final label in ['Épinards', 'Pain', 'Épices']) {
        state.addItem(first, label);
      }
      final second = state.createList('B', []).id;
      expect(state.suggestItems(second, 'ep'), ['Épices', 'Épinards']);
      expect(state.suggestItems(second, 'nards'), isEmpty);
      expect(state.suggestItems(second, ''), isEmpty);
      state.addItem(second, 'épices');
      expect(state.suggestItems(second, 'ép'), ['Épinards']);
      state.deleteList(first);
      expect(state.suggestItems(second, 'pa'), ['Pain']);
    });
  });

  test('restaure listes, coches et historique', () async {
    final storage = MemoryStorage();
    final state = await loadState(storage);
    final id = state.createList('Semaine', ['lidl']).id;
    state.addItem(id, 'Lait');
    state.setItemChecked(id, state.listById(id)!.items.single.id, true);
    await pumpEventQueue();

    final restored = await loadState(storage);
    expect(restored.lists.single.title, 'Semaine');
    expect(restored.lists.single.storeIds, ['lidl']);
    expect(restored.lists.single.checkedCount, 1);
    final other = restored.createList('Autre', []).id;
    expect(restored.suggestItems(other, 'la'), ['Lait']);
  });

  test('un nouveau catalogue met à jour les magasins sans casser les '
      'listes', () async {
    final storage = MemoryStorage();
    final state = await loadState(storage);
    state.createList('Semaine', ['lidl', 'intermarche']);
    await pumpEventQueue();

    final updated = await loadState(
      storage,
      '[{"id":"intermarche","name":"Inter"},{"name":"Auchan"}]',
    );
    expect(updated.searchStores('').map((s) => s.name), ['Inter', 'Auchan']);
    expect(
      updated.storesByIds(updated.lists.single.storeIds).map((s) => s.name),
      ['Lidl', 'Inter'],
    );
  });

  test('signale un échec de sauvegarde puis son rétablissement', () async {
    final storage = MemoryStorage();
    final state = await loadState(storage);
    storage.failing = true;
    state.createList('A', []);
    await pumpEventQueue();
    expect(state.saveFailed, isTrue);
    storage.failing = false;
    state.createList('B', []);
    await pumpEventQueue();
    expect(state.saveFailed, isFalse);
  });
}
