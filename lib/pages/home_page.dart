import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../models/shopping_list.dart';
import '../widgets/store_logo.dart';
import 'list_detail_page.dart';
import 'list_form_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.state});

  final AppState state;

  void _open(BuildContext context, String id) => Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) => ListDetailPage(state: state, listId: id),
    ),
  );

  Future<void> _create(BuildContext context) async {
    final id = await Navigator.push(
      context,
      MaterialPageRoute<String>(builder: (_) => ListFormPage(state: state)),
    );
    if (id != null && context.mounted) _open(context, id);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Mes courses')),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: () => _create(context),
      icon: const Icon(Icons.add),
      label: const Text('Nouvelle liste'),
    ),
    body: ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final lists = state.lists;
        if (lists.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: Text(
                'Aucune liste pour le moment.\nCréez votre première liste !',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView.builder(
              // Laisse la place au bouton flottant.
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 96),
              itemCount: lists.length,
              itemBuilder: (context, index) => _ListCard(
                state: state,
                list: lists[index],
                onTap: () => _open(context, lists[index].id),
              ),
            ),
          ),
        );
      },
    ),
  );
}

class _ListCard extends StatelessWidget {
  const _ListCard({
    required this.state,
    required this.list,
    required this.onTap,
  });

  final AppState state;
  final ShoppingList list;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final stores = state.storesByIds(list.storeIds);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(list.title, style: theme.textTheme.titleMedium),
              const SizedBox(height: 4),
              Text(
                list.items.isEmpty
                    ? 'Liste vide'
                    : '${list.checkedCount}/${list.items.length} cochés',
                style: theme.textTheme.bodySmall,
              ),
              if (stores.isNotEmpty) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [for (final store in stores) StoreLogo(store)],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
