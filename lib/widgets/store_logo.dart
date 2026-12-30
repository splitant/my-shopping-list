import 'package:material_ui/material_ui.dart';

import '../models/store.dart';

/// Logo d'une enseigne, ou son initiale si aucun logo n'est embarqué.
class StoreLogo extends StatelessWidget {
  const StoreLogo(this.store, {super.key, this.size = 32});

  final Store store;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size / 4),
        border: Border.all(color: colors.outlineVariant),
      ),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(size / 4)),
      child: Image.asset(
        store.logoAsset,
        semanticLabel: store.name,
        filterQuality: FilterQuality.medium,
        errorBuilder: (_, _, _) => ColoredBox(
          color: colors.secondaryContainer,
          child: Center(
            child: Text(
              store.name.characters.first.toUpperCase(),
              style: TextStyle(
                fontSize: size / 2,
                color: colors.onSecondaryContainer,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
