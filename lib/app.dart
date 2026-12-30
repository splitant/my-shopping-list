import 'package:material_ui/material_ui.dart';

import 'data/app_state.dart';
import 'pages/home_page.dart';

class ShoppingApp extends StatelessWidget {
  const ShoppingApp({super.key, required this.state});

  final AppState state;

  static ThemeData _theme(Brightness brightness) => ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF2E7D32),
      brightness: brightness,
    ),
  );

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Mes courses',
    debugShowCheckedModeBanner: false,
    theme: _theme(Brightness.light),
    darkTheme: _theme(Brightness.dark),
    locale: const Locale('fr'),
    supportedLocales: const [Locale('fr')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    builder: (context, child) => ListenableBuilder(
      listenable: state,
      builder: (context, _) => Column(
        children: [
          if (state.saveFailed)
            Material(
              color: Theme.of(context).colorScheme.errorContainer,
              child: const SafeArea(
                bottom: false,
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: Center(
                    child: Text(
                      'La sauvegarde a échoué : les dernières modifications '
                      'risquent d’être perdues.',
                    ),
                  ),
                ),
              ),
            ),
          Expanded(child: child!),
        ],
      ),
    ),
    home: HomePage(state: state),
  );
}
