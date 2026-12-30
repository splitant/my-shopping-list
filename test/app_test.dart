import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_shopping_list/app.dart';

import 'helpers.dart';

void main() {
  testWidgets('créer une liste avec un magasin', (tester) async {
    final state = await loadState();
    await tester.pumpWidget(ShoppingApp(state: state));
    await tester.tap(find.text('Nouvelle liste'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Créer'));
    await tester.pumpAndSettle();
    expect(find.text('Le titre est obligatoire'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('title-field')), 'Semaine');
    await tester.enterText(find.byKey(const Key('store-field')), 'inter');
    await tester.pumpAndSettle();
    expect(find.text('Lidl'), findsNothing);
    await tester.tap(find.text('Intermarché'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(InputChip, 'Intermarché'), findsOneWidget);

    await tester.tap(find.text('Créer'));
    await tester.pumpAndSettle();
    expect(state.lists.single.storeIds, ['intermarche']);
    expect(find.text('Ajouter un élément'), findsOneWidget);
  });

  testWidgets('enchaîner les magasins au clavier', (tester) async {
    final state = await loadState();
    await tester.pumpWidget(ShoppingApp(state: state));
    await tester.tap(find.text('Nouvelle liste'));
    await tester.pumpAndSettle();
    final field = find.byKey(const Key('store-field'));
    for (final query in ['inter', 'lid']) {
      await tester.enterText(field, query);
      await tester.pumpAndSettle();
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(tester.widget<TextField>(field).focusNode!.hasFocus, isTrue);
    }
    expect(find.byType(InputChip), findsNWidgets(2));
  });

  testWidgets('ajout, suggestion, doublon et coche', (tester) async {
    final state = await loadState();
    final old = state.createList('Ancienne', []).id;
    state.addItem(old, 'Lait de coco');
    state.createList('Semaine', []);
    await tester.pumpWidget(ShoppingApp(state: state));
    await tester.tap(find.text('Semaine'));
    await tester.pumpAndSettle();
    final field = find.byKey(const Key('item-field'));

    // Entrée ajoute le texte saisi, pas la suggestion affichée.
    await tester.enterText(field, 'Lait');
    await tester.pump();
    expect(find.widgetWithText(ActionChip, 'Lait de coco'), findsOneWidget);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(CheckboxListTile, 'Lait'), findsOneWidget);

    await tester.enterText(field, 'la');
    await tester.pump();
    await tester.tap(find.widgetWithText(ActionChip, 'Lait de coco'));
    await tester.pumpAndSettle();
    expect(find.byType(CheckboxListTile), findsNWidgets(2));

    await tester.enterText(field, 'LAIT');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(
      find.text('« LAIT » est déjà présent dans la liste'),
      findsOneWidget,
    );
    expect(find.byType(CheckboxListTile), findsNWidgets(2));

    await tester.tap(find.widgetWithText(CheckboxListTile, 'Lait'));
    await tester.pumpAndSettle();
    expect(find.text('Cochés (1)'), findsOneWidget);
    await tester.tap(find.widgetWithText(CheckboxListTile, 'Lait'));
    await tester.pumpAndSettle();
    expect(find.text('Cochés (1)'), findsNothing);
  });

  testWidgets('supprimer une liste après confirmation', (tester) async {
    final state = await loadState();
    state.createList('Semaine', []);
    await tester.pumpWidget(ShoppingApp(state: state));
    await tester.tap(find.text('Semaine'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Supprimer la liste'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Supprimer'));
    await tester.pumpAndSettle();
    expect(state.lists, isEmpty);
    expect(find.textContaining('Aucune liste'), findsOneWidget);
  });
}
