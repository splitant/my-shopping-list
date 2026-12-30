class ShoppingItem {
  const ShoppingItem({
    required this.id,
    required this.label,
    this.checked = false,
  });

  factory ShoppingItem.fromJson(Map<String, dynamic> json) => ShoppingItem(
    id: json['id'] as String,
    label: json['label'] as String,
    checked: json['checked'] as bool? ?? false,
  );

  final String id;
  final String label;
  final bool checked;

  ShoppingItem copyWith({bool? checked}) =>
      ShoppingItem(id: id, label: label, checked: checked ?? this.checked);

  Map<String, dynamic> toJson() => {
    'id': id,
    'label': label,
    'checked': checked,
  };
}

class ShoppingList {
  const ShoppingList({
    required this.id,
    required this.title,
    this.storeIds = const [],
    this.items = const [],
  });

  factory ShoppingList.fromJson(Map<String, dynamic> json) => ShoppingList(
    id: json['id'] as String,
    title: json['title'] as String,
    storeIds: (json['storeIds'] as List? ?? const []).cast<String>(),
    items: [
      for (final item in json['items'] as List? ?? const [])
        ShoppingItem.fromJson(item as Map<String, dynamic>),
    ],
  );

  final String id;
  final String title;
  final List<String> storeIds;
  final List<ShoppingItem> items;

  int get checkedCount => items.where((item) => item.checked).length;

  ShoppingList copyWith({
    String? title,
    List<String>? storeIds,
    List<ShoppingItem>? items,
  }) => ShoppingList(
    id: id,
    title: title ?? this.title,
    storeIds: storeIds ?? this.storeIds,
    items: items ?? this.items,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'storeIds': storeIds,
    'items': [for (final item in items) item.toJson()],
  };
}
