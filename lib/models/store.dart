import '../utils/text.dart';

/// Une enseigne du catalogue.
class Store {
  const Store({required this.id, required this.name});

  /// Lit une entrée du catalogue ou de la sauvegarde. L'identifiant est déduit
  /// du nom, sauf si un champ `id` est fourni (utile pour renommer une enseigne).
  factory Store.fromJson(Map<String, dynamic> json) {
    final name = json['name'] as String;
    return Store(id: json['id'] as String? ?? slugify(name), name: name);
  }

  final String id;
  final String name;

  String get logoAsset => 'assets/logos/$id.png';

  Map<String, dynamic> toJson() => {'id': id, 'name': name};
}
