import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../models/store.dart';
import 'store_logo.dart';

/// Champ autocomplete multi-sélection de magasins.
class StorePicker extends StatefulWidget {
  const StorePicker({
    super.key,
    required this.state,
    required this.selectedIds,
    required this.onChanged,
  });

  final AppState state;
  final List<String> selectedIds;
  final ValueChanged<List<String>> onChanged;

  @override
  State<StorePicker> createState() => _StorePickerState();
}

class _StorePickerState extends State<StorePicker> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _add(Store store) {
    _controller.clear();
    if (!widget.selectedIds.contains(store.id)) {
      widget.onChanged([...widget.selectedIds, store.id]);
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      LayoutBuilder(
        builder: (context, constraints) => RawAutocomplete<Store>(
          textEditingController: _controller,
          focusNode: _focusNode,
          displayStringForOption: (store) => store.name,
          optionsBuilder: (value) => widget.state.searchStores(
            value.text,
            excluding: widget.selectedIds,
          ),
          onSelected: _add,
          fieldViewBuilder: (context, controller, focusNode, onSubmitted) =>
              TextField(
                key: const Key('store-field'),
                controller: controller,
                focusNode: focusNode,
                decoration: const InputDecoration(
                  labelText: 'Ajouter un magasin',
                  prefixIcon: Icon(Icons.storefront),
                  border: OutlineInputBorder(),
                ),
                // Garde le focus pour enchaîner les magasins au clavier.
                onEditingComplete: () {},
                onSubmitted: (_) => onSubmitted(),
              ),
          optionsViewBuilder: (context, onSelected, options) => Align(
            alignment: AlignmentDirectional.topStart,
            child: Material(
              elevation: 4,
              borderRadius: BorderRadius.circular(8),
              clipBehavior: Clip.antiAlias,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: 280,
                  maxWidth: constraints.maxWidth,
                ),
                child: ListView.builder(
                  padding: EdgeInsets.zero,
                  shrinkWrap: true,
                  itemCount: options.length,
                  itemBuilder: (context, index) {
                    final store = options.elementAt(index);
                    return ListTile(
                      leading: StoreLogo(store),
                      title: Text(store.name),
                      selected:
                          AutocompleteHighlightedOption.of(context) == index,
                      onTap: () => onSelected(store),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
      const SizedBox(height: 12),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final store in widget.state.storesByIds(widget.selectedIds))
            InputChip(
              avatar: StoreLogo(store, size: 24),
              label: Text(store.name),
              deleteButtonTooltipMessage: 'Retirer ${store.name}',
              onDeleted: () => widget.onChanged([
                for (final id in widget.selectedIds)
                  if (id != store.id) id,
              ]),
            ),
        ],
      ),
    ],
  );
}
