import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'data/app_state.dart';
import 'data/storage.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final state = await AppState.load(
    storage: await FileStorage.open(),
    catalogJson: await rootBundle.loadString('french_grocery_chains.json'),
  );
  runApp(ShoppingApp(state: state));
}
