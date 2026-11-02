import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../api/client.dart';
import '../config.dart';
import '../models.dart';

class CatalogState extends ChangeNotifier {
  CatalogState(this._api);

  final ApiClient _api;

  Store store = const Store(name: 'Hasan Trade Electronics');
  List<ShopCategory> categories = const [];
  List<Brand> brands = const [];
  List<Product> featured = const [];
  List<CategoryRow> rows = const [];
  List<HeroSlide> hero = const [];
  List<HomeBlock> blocks = const [];
  String? error;
  bool loading = true;

  String get apiUrl => _api.baseUrl;

  List<ShopCategory> get parentCategories =>
      categories.where((item) => item.parentId == null && item.slug != 'ac-servicing').toList();

  List<ShopCategory> childrenOf(String id) => categories.where((item) => item.parentId == id).toList();

  Future<void> restoreApiUrl() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString('apiUrl')?.replaceAll(RegExp(r'/$'), '');
      if (saved != null && saved.isNotEmpty && !(saved.contains('10.0.2.2') && defaultTargetPlatform == TargetPlatform.iOS)) {
        _api.baseUrl = saved;
      } else {
        _api.baseUrl = AppConfig.defaultApiUrl;
      }
    } catch (_) {
      _api.baseUrl = AppConfig.defaultApiUrl;
    }
  }

  Future<void> setApiUrl(String url) async {
    final next = url.trim().replaceAll(RegExp(r'/$'), '');
    _api.baseUrl = next.isEmpty ? AppConfig.defaultApiUrl : next;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('apiUrl', _api.baseUrl);
    } catch (_) {}
    notifyListeners();
    await load();
  }

  Future<bool> shouldShowOffer() async {
    final popup = store.popup;
    if (popup == null || !popup.enabled || !popup.hasContent) return false;
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString('offer_${popup.version}') != '1';
    } catch (_) {
      return true;
    }
  }

  Future<void> dismissOffer() async {
    final popup = store.popup;
    if (popup == null) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('offer_${popup.version}', '1');
    } catch (_) {}
  }

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      final settings = await _api.get<Map<String, dynamic>>('/v1/settings');
      store = Store.fromJson(settings);
      final home = await _api.get<Map<String, dynamic>>('/v1/catalog/home');
      featured = [
        for (final item in (home['featured'] as List? ?? []))
          if (item is Map<String, dynamic>) Product.fromJson(item),
      ];
      categories = [
        for (final item in (home['categories'] as List? ?? []))
          if (item is Map<String, dynamic>) ShopCategory.fromJson(item),
      ];
      try {
        final all = await _api.get<List<dynamic>>('/v1/catalog/categories');
        categories = [
          for (final item in all)
            if (item is Map<String, dynamic>) ShopCategory.fromJson(item),
        ];
      } catch (_) {}
      brands = [
        for (final item in (home['brands'] as List? ?? []))
          if (item is Map<String, dynamic>) Brand.fromJson(item),
      ];
      rows = [
        for (final item in (home['categoryRows'] as List? ?? []))
          if (item is Map<String, dynamic>)
            CategoryRow(
              slug: item['slug'] as String? ?? '',
              title: item['title'] as String? ?? '',
              products: [
                for (final product in (item['products'] as List? ?? []))
                  if (product is Map<String, dynamic>) Product.fromJson(product),
              ],
            ),
      ];
      blocks = [
        for (final item in (home['sections'] as List? ?? []))
          if (item is Map<String, dynamic>) _blockFrom(item),
      ];
      hero = _heroFrom(rows);
    } catch (err) {
      error = err.toString();
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  HomeBlock _blockFrom(Map<String, dynamic> json) {
    final payload = json['payload'];
    final data = payload is Map<String, dynamic> ? payload : const <String, dynamic>{};
    return HomeBlock(
      type: json['type'] as String? ?? '',
      title: json['title'] as String?,
      categorySlug: data['categorySlug'] as String?,
      body: data['body'] as String?,
      items: [
        for (final item in (data['items'] as List? ?? []))
          if (item is Map && item['image'] is String && (item['image'] as String).isNotEmpty)
            PromoBanner(
              image: item['image'] as String,
              href: item['href'] as String?,
              alt: item['alt'] as String?,
            ),
      ],
    );
  }

  List<HeroSlide> _heroFrom(List<CategoryRow> source) {
    const order = ['air-conditioner', 'generator', 'ac-spare-parts', 'camera', 'refrigerator-and-freezer', 'television'];
    const titles = {
      'air-conditioner': 'Air conditioners',
      'generator': 'Diesel generators',
      'ac-spare-parts': 'Gas charging & spare parts',
      'camera': 'CCTV & surveillance',
      'refrigerator-and-freezer': 'Refrigerators & freezers',
      'television': 'Smart televisions',
    };
    final slides = <HeroSlide>[];
    for (final slug in order) {
      CategoryRow? row;
      for (final item in source) {
        if (item.slug == slug) row = item;
      }
      final withImage = row?.products.where((item) => item.images.isNotEmpty).toList() ?? const <Product>[];
      final product = withImage.isNotEmpty
          ? withImage.first
          : (row != null && row.products.isNotEmpty ? row.products.first : null);
      if (product == null) continue;
      slides.add(
        HeroSlide(
          title: titles[slug] ?? row!.title,
          productName: product.name,
          slug: product.slug,
          price: product.variant?.price ?? 0,
          image: product.images.isEmpty ? null : product.images.first,
          brand: product.brandName,
        ),
      );
    }
    return slides;
  }

  Future<ShopResult> search({
    String q = '',
    String? category,
    String? brand,
    String sort = 'name',
    double? minPrice,
    double? maxPrice,
    int page = 1,
    int perPage = 24,
  }) async {
    final data = await _api.get<Map<String, dynamic>>(
      '/v1/catalog/products',
      query: {
        'page': '$page',
        'perPage': '$perPage',
        'sort': sort,
        if (q.trim().isNotEmpty) 'q': q.trim(),
        if (category != null && category.isNotEmpty) 'category': category,
        if (brand != null && brand.isNotEmpty) 'brand': brand,
        if (minPrice != null && minPrice > 0) 'minPrice': minPrice.round().toString(),
        if (maxPrice != null && maxPrice < 699000) 'maxPrice': maxPrice.round().toString(),
      },
    );
    final items = [
      for (final item in (data['items'] as List? ?? []))
        if (item is Map<String, dynamic>) Product.fromJson(item),
    ];
    return ShopResult(
      items: items,
      total: (data['total'] as num?)?.toInt() ?? items.length,
      page: (data['page'] as num?)?.toInt() ?? page,
      perPage: (data['perPage'] as num?)?.toInt() ?? perPage,
    );
  }

  Future<Product> product(String slug) async {
    final data = await _api.get<Map<String, dynamic>>('/v1/catalog/products/$slug');
    return Product.fromJson(data);
  }

  Future<List<StoreOrder>> myOrders({bool staff = false, String? status}) async {
    final data = await _api.get<List<dynamic>>(
      staff ? '/v1/orders' : '/v1/orders/mine',
      query: staff && status != null && status.isNotEmpty ? {'status': status} : null,
    );
    return [
      for (final item in data)
        if (item is Map<String, dynamic>) StoreOrder.fromJson(item),
    ];
  }

  Future<StoreOrder> order(String id, {bool staff = false}) async {
    final data = await _api.get<Map<String, dynamic>>(staff ? '/v1/orders/$id' : '/v1/orders/mine/$id');
    return StoreOrder.fromJson(data);
  }

  Future<AdminOverview> adminOverview() async {
    final data = await _api.get<Map<String, dynamic>>('/v1/reports/overview');
    return AdminOverview.fromJson(data);
  }

  Future<StoreOrder> setOrderStatus(String id, String status) async {
    final data = await _api.post<Map<String, dynamic>>('/v1/orders/$id/status', body: {'status': status});
    return StoreOrder.fromJson(data);
  }

  Future<Map<String, dynamic>> checkout(Map<String, dynamic> body) {
    return _api.post<Map<String, dynamic>>('/v1/checkout', body: body);
  }

  Future<Map<String, dynamic>> previewCoupon(String code, List<CartItem> items) {
    return _api.post<Map<String, dynamic>>('/v1/checkout/coupon', body: {
      'code': code,
      'items': [
        for (final item in items) {'variantId': item.variantId, 'quantity': item.quantity},
      ],
    });
  }

  Future<WarrantyCoverage> lookupWarranty({required String serial, required String phone}) async {
    final data = await _api.get<Map<String, dynamic>>(
      '/v1/warranties/lookup',
      query: {'serial': serial.trim(), 'phone': phone.trim()},
    );
    return WarrantyCoverage.fromJson(data);
  }

  Future<void> claimWarranty({required String serial, required String phone, required String description}) {
    return _api.post('/v1/warranties/claims', body: {
      'serial': serial.trim(),
      'phone': phone.trim(),
      'description': description.trim(),
    });
  }
}
