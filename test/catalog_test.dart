import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:my_shopping_list/models/store.dart';

void main() {
  final stores = [
    for (final entry in jsonDecode(
      File('french_grocery_chains.json').readAsStringSync(),
    ) as List)
      Store.fromJson(entry as Map<String, dynamic>),
  ];

  test('identifiants uniques', () {
    expect(stores, isNotEmpty);
    expect({for (final store in stores) store.id}.length, stores.length);
  });

  for (final store in stores) {
    test('logo présent : ${store.name}', () {
      expect(
        File(store.logoAsset).existsSync(),
        isTrue,
        reason: store.logoAsset,
      );
    });
  }
}
