import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../models/shopping_list.dart';
import '../widgets/store_picker.dart';

/// Création d'une liste, ou modification de [list]. Renvoie l'identifiant de la
/// liste enregistrée.
class ListFormPage extends StatefulWidget {
  const ListFormPage({super.key, required this.state, this.list});

  final AppState state;
  final ShoppingList? list;

  @override
  State<ListFormPage> createState() => _ListFormPageState();
}

class _ListFormPageState extends State<ListFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.list?.title);
  late List<String> _storeIds = [...?widget.list?.storeIds];

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    var id = widget.list?.id;
    if (id == null) {
      id = widget.state.createList(_title.text, _storeIds).id;
    } else {
      widget.state.updateList(id, title: _title.text, storeIds: _storeIds);
    }
    Navigator.pop(context, id);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.list == null ? 'Nouvelle liste' : 'Modifier la liste'),
    ),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextFormField(
                key: const Key('title-field'),
                controller: _title,
                autofocus: widget.list == null,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Titre',
                  border: OutlineInputBorder(),
                ),
                validator: (value) => (value ?? '').trim().isEmpty
                    ? 'Le titre est obligatoire'
                    : null,
              ),
              const SizedBox(height: 16),
              StorePicker(
                state: widget.state,
                selectedIds: _storeIds,
                onChanged: (ids) => setState(() => _storeIds = ids),
              ),
              const SizedBox(height: 24),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: FilledButton(
                  onPressed: _submit,
                  child: Text(widget.list == null ? 'Créer' : 'Enregistrer'),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
