import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models.dart';

class CartState extends ChangeNotifier {
  final items = <CartItem>[];

  int get count => items.fold(0, (sum, item) => sum + item.quantity);
  double get subtotal => items.fold(0, (sum, item) => sum + item.lineTotal);

  Future<void> restore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('cart');
      if (raw == null) return;
      final list = jsonDecode(raw) as List;
      items
        ..clear()
        ..addAll(list.whereType<Map>().map((item) => CartItem.fromJson(Map<String, dynamic>.from(item))));
    } catch (_) {}
    notifyListeners();
  }

  Future<void> add(Product product, {int quantity = 1, Variant? variant}) async {
    final incoming = CartItem.fromProduct(product, quantity: quantity, variant: variant);
    final index = items.indexWhere((item) => item.variantId == incoming.variantId);
    if (index == -1) {
      items.add(incoming);
    } else {
      items[index].quantity = (items[index].quantity + quantity).clamp(1, 99);
    }
    await _persist();
  }

  Future<void> setQty(String variantId, int quantity) async {
    if (quantity < 1) {
      items.removeWhere((item) => item.variantId == variantId);
    } else {
      final index = items.indexWhere((item) => item.variantId == variantId);
      if (index != -1) items[index].quantity = quantity;
    }
    await _persist();
  }

  Future<void> clear() async {
    items.clear();
    await _persist();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('cart', jsonEncode(items.map((item) => item.toJson()).toList()));
    notifyListeners();
  }
}
