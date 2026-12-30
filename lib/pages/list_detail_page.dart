import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../models/shopping_list.dart';
import '../widgets/store_logo.dart';
import 'list_form_page.dart';

class ListDetailPage extends StatefulWidget {
  const ListDetailPage({super.key, required this.state, required this.listId});

  final AppState state;
  final String listId;

  @override
  State<ListDetailPage> createState() => _ListDetailPageState();
}

class _ListDetailPageState extends State<ListDetailPage> {
  final _input = TextEditingController();
  final _inputFocus = FocusNode();

  @override
  void dispose() {
    _input.dispose();
    _inputFocus.dispose();
    super.dispose();
  }

  void _add(String text) {
    final result = widget.state.addItem(widget.listId, text);
    if (result == AddItemResult.duplicate) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('« ${text.trim()} » est déjà présent dans la liste'),
          ),
        );
    }
    _input.clear();
    // Le focus reste dans le champ pour enchaîner les saisies.
    _inputFocus.requestFocus();
  }

  void _edit(ShoppingList list) => Navigator.push(
    context,
    MaterialPageRoute<String>(
      builder: (_) => ListFormPage(state: widget.state, list: list),
    ),
  );

  Future<void> _delete(ShoppingList list) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer la liste ?'),
        content: Text('« ${list.title} » sera définitivement supprimée.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    Navigator.pop(context);
    widget.state.deleteList(list.id);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.state,
    builder: (context, _) {
      final list = widget.state.listById(widget.listId);
      // La liste vient d'être supprimée, la page est en train de se fermer.
      if (list == null) return const Scaffold();

      final stores = widget.state.storesByIds(list.storeIds);
      final checked = list.items.where((item) => item.checked).toList();
      final unchecked = list.items.where((item) => !item.checked).toList();
      return Scaffold(
        appBar: AppBar(
          title: Text(list.title),
          actions: [
            IconButton(
              tooltip: 'Modifier la liste',
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => _edit(list),
            ),
            IconButton(
              tooltip: 'Supprimer la liste',
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _delete(list),
            ),
          ],
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (stores.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final store in stores)
                            Tooltip(
                              message: store.name,
                              child: StoreLogo(store, size: 40),
                            ),
                        ],
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: TextField(
                      key: const Key('item-field'),
                      controller: _input,
                      focusNode: _inputFocus,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        hintText: 'Ajouter un élément',
                        prefixIcon: const Icon(Icons.add),
                        suffixIcon: IconButton(
                          tooltip: 'Ajouter',
                          icon: const Icon(Icons.check),
                          onPressed: () => _add(_input.text),
                        ),
                        border: const OutlineInputBorder(),
                      ),
                      // Remplace la fermeture du clavier par défaut.
                      onEditingComplete: () {},
                      onSubmitted: _add,
                    ),
                  ),
                  ValueListenableBuilder(
                    valueListenable: _input,
                    builder: (context, value, _) => _Suggestions(
                      labels: widget.state.suggestItems(list.id, value.text),
                      onSelected: _add,
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      children: [
                        for (final item in unchecked) _tile(list, item),
                        if (checked.isNotEmpty) ...[
                          const Divider(),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            child: Text(
                              'Cochés (${checked.length})',
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                          ),
                          for (final item in checked) _tile(list, item),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );

  Widget _tile(ShoppingList list, ShoppingItem item) => CheckboxListTile(
    key: ValueKey(item.id),
    controlAffinity: ListTileControlAffinity.leading,
    value: item.checked,
    onChanged: (value) =>
        widget.state.setItemChecked(list.id, item.id, value ?? false),
    title: Text(
      item.label,
      style: item.checked
          ? TextStyle(
              decoration: TextDecoration.lineThrough,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            )
          : null,
    ),
    secondary: IconButton(
      tooltip: 'Supprimer ${item.label}',
      icon: const Icon(Icons.close),
      onPressed: () => widget.state.removeItem(list.id, item.id),
    ),
  );
}

class _Suggestions extends StatelessWidget {
  const _Suggestions({required this.labels, required this.onSelected});

  final List<String> labels;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    if (labels.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final label in labels)
            ActionChip(
              avatar: const Icon(Icons.history),
              label: Text(label),
              onPressed: () => onSelected(label),
            ),
        ],
      ),
    );
  }
}
