import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../api/client.dart';
import '../models.dart';

class SavedState extends ChangeNotifier {
  SavedState(this._api);

  final ApiClient _api;
  final wishlist = <Product>[];
  final compare = <Product>[];
  final reviews = <String, List<ProductReview>>{};

  bool isWishlisted(String id) => wishlist.any((item) => item.id == id);
  bool isCompared(String id) => compare.any((item) => item.id == id);

  Future<void> syncWithAccount() async {
    if (_api.accessToken == null) return;
    try {
      final data = await _api.get<List<dynamic>>('/v1/account/wishlist');
      final remote = [
        for (final item in data)
          if (item is Map<String, dynamic>) Product.fromJson(item),
      ];
      final byId = {for (final item in remote) item.id: item};
      for (final local in List<Product>.from(wishlist)) {
        if (byId.containsKey(local.id)) continue;
        try {
          await _api.post('/v1/account/wishlist', body: {'productId': local.id});
          byId[local.id] = local;
        } catch (_) {}
      }
      wishlist
        ..clear()
        ..addAll(byId.values);
      await _persistList('wishlist', wishlist);
    } catch (_) {}
  }

  Future<void> clearCompare() async {
    compare.clear();
    await _persistList('compare', compare);
  }

  Future<void> restore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      wishlist
        ..clear()
        ..addAll(_readProducts(prefs.getString('wishlist')));
      compare
        ..clear()
        ..addAll(_readProducts(prefs.getString('compare')));
      final rawReviews = prefs.getString('reviews');
      if (rawReviews != null) {
        final map = jsonDecode(rawReviews) as Map<String, dynamic>;
        reviews
          ..clear()
          ..addAll({
            for (final entry in map.entries)
              entry.key: [
                for (final item in (entry.value as List))
                  if (item is Map) ProductReview.fromJson(Map<String, dynamic>.from(item)),
              ],
          });
      }
    } catch (_) {}
    notifyListeners();
  }

  Future<void> toggleWishlist(Product product) async {
    final exists = isWishlisted(product.id);
    if (exists) {
      wishlist.removeWhere((item) => item.id == product.id);
      if (_api.accessToken != null) {
        try {
          await _api.delete('/v1/account/wishlist/${product.id}');
        } catch (_) {}
      }
    } else {
      wishlist.add(product);
      if (_api.accessToken != null) {
        try {
          await _api.post('/v1/account/wishlist', body: {'productId': product.id});
        } catch (_) {}
      }
    }
    await _persistList('wishlist', wishlist);
  }

  Future<String?> toggleCompare(Product product) async {
    if (isCompared(product.id)) {
      compare.removeWhere((item) => item.id == product.id);
    } else {
      if (compare.length >= 4) return 'Compare is limited to 4 products';
      compare.add(product);
    }
    await _persistList('compare', compare);
    return null;
  }

  List<ProductReview> reviewsFor(String slug) => reviews[slug] ?? const [];

  Future<void> addReview({required String slug, required String name, required int rating, required String comment}) async {
    final item = ProductReview(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      rating: rating,
      comment: comment,
      createdAt: DateTime.now(),
    );
    reviews[slug] = [item, ...reviewsFor(slug)];
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        'reviews',
        jsonEncode({for (final entry in reviews.entries) entry.key: entry.value.map((row) => row.toJson()).toList()}),
      );
    } catch (_) {}
    notifyListeners();
  }

  List<Product> _readProducts(String? raw) {
    if (raw == null) return [];
    final list = jsonDecode(raw) as List;
    return [
      for (final item in list)
        if (item is Map) Product.fromJson(Map<String, dynamic>.from(item)),
    ];
  }

  Future<void> _persistList(String key, List<Product> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, jsonEncode(items.map((item) => item.toJson()).toList()));
    notifyListeners();
  }
}
