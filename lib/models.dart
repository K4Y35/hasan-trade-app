class OfferPopup {
  const OfferPopup({
    required this.enabled,
    this.title,
    this.body,
    this.imageUrl,
    this.ctaLabel,
    this.ctaUrl,
    this.version = '',
  });

  final bool enabled;
  final String? title;
  final String? body;
  final String? imageUrl;
  final String? ctaLabel;
  final String? ctaUrl;
  final String version;

  bool get hasContent =>
      (imageUrl?.isNotEmpty ?? false) || (title?.trim().isNotEmpty ?? false) || (body?.trim().isNotEmpty ?? false);
}

class Store {
  const Store({
    required this.name,
    this.tagline,
    this.description,
    this.logoUrl,
    this.phone,
    this.whatsapp,
    this.email,
    this.address,
    this.hours,
    this.currencySymbol = '৳',
    this.facebookUrl,
    this.instagramUrl,
    this.youtubeUrl,
    this.popup,
  });

  final String name;
  final String? tagline;
  final String? description;
  final String? logoUrl;
  final String? phone;
  final String? whatsapp;
  final String? email;
  final String? address;
  final String? hours;
  final String currencySymbol;
  final String? facebookUrl;
  final String? instagramUrl;
  final String? youtubeUrl;
  final OfferPopup? popup;

  factory Store.fromJson(Map<String, dynamic> json) {
    final nested = json['store'];
    final data = nested is Map<String, dynamic> ? nested : json;
    final popup = data['popup'];
    return Store(
      name: (data['name'] as String?)?.trim().isNotEmpty == true ? data['name'] as String : 'Hasan Trade Electronics',
      tagline: data['tagline'] as String?,
      description: data['description'] as String?,
      logoUrl: data['logoUrl'] as String?,
      phone: data['phone'] as String?,
      whatsapp: data['whatsapp'] as String?,
      email: data['email'] as String?,
      address: data['address'] as String?,
      hours: data['hours'] as String?,
      currencySymbol: (data['currencySymbol'] as String?) ?? '৳',
      facebookUrl: data['facebookUrl'] as String?,
      instagramUrl: data['instagramUrl'] as String?,
      youtubeUrl: data['youtubeUrl'] as String?,
      popup: popup is Map<String, dynamic>
          ? OfferPopup(
              enabled: popup['enabled'] == true,
              title: popup['title'] as String?,
              body: popup['body'] as String?,
              imageUrl: popup['imageUrl'] as String?,
              ctaLabel: popup['ctaLabel'] as String?,
              ctaUrl: popup['ctaUrl'] as String?,
              version: popup['version'] as String? ?? '',
            )
          : null,
    );
  }
}

class Brand {
  const Brand({required this.id, required this.name, required this.slug, this.logoUrl});

  final String id;
  final String name;
  final String slug;
  final String? logoUrl;

  factory Brand.fromJson(Map<String, dynamic> json) {
    return Brand(
      id: json['id'] as String,
      name: json['name'] as String,
      slug: json['slug'] as String,
      logoUrl: json['logoUrl'] as String?,
    );
  }
}

class HeroSlide {
  const HeroSlide({
    required this.title,
    required this.productName,
    required this.slug,
    required this.price,
    this.image,
    this.brand,
  });

  final String title;
  final String productName;
  final String slug;
  final double price;
  final String? image;
  final String? brand;
}

class Variant {
  const Variant({
    required this.id,
    required this.sku,
    required this.price,
    this.name,
    this.compareAtPrice,
    this.isDefault = false,
  });

  final String id;
  final String sku;
  final String? name;
  final double price;
  final double? compareAtPrice;
  final bool isDefault;

  factory Variant.fromJson(Map<String, dynamic> json) {
    return Variant(
      id: json['id'] as String,
      sku: (json['sku'] as String?) ?? '',
      name: json['name'] as String?,
      price: _toDouble(json['price']),
      compareAtPrice: json['compareAtPrice'] == null ? null : _toDouble(json['compareAtPrice']),
      isDefault: json['isDefault'] == true,
    );
  }
}

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.slug,
    required this.variants,
    required this.images,
    required this.specs,
    this.shortDescription,
    this.description,
    this.warrantyMonths = 0,
    this.brandName,
    this.brandSlug,
    this.categories = const [],
    this.categorySlugs = const [],
    this.inStock = true,
    this.stockQty = 0,
    this.related = const [],
  });

  final String id;
  final String name;
  final String slug;
  final String? shortDescription;
  final String? description;
  final int warrantyMonths;
  final String? brandName;
  final String? brandSlug;
  final List<String> categories;
  final List<String> categorySlugs;
  final List<Variant> variants;
  final List<String> images;
  final List<({String name, String value})> specs;
  final bool inStock;
  final int stockQty;
  final List<Product> related;

  Variant? get variant {
    for (final item in variants) {
      if (item.isDefault) return item;
    }
    return variants.isEmpty ? null : variants.first;
  }

  String? get sku => variant?.sku;
  bool get hasPrice => (variant?.price ?? 0) > 0;
  bool get canBuy => inStock && hasPrice;

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as String,
      name: json['name'] as String,
      slug: json['slug'] as String,
      shortDescription: json['shortDescription'] as String?,
      description: json['description'] as String?,
      warrantyMonths: (json['warrantyMonths'] as num?)?.toInt() ?? 0,
      brandName: json['brand'] is Map ? json['brand']['name'] as String? : null,
      brandSlug: json['brand'] is Map ? json['brand']['slug'] as String? : null,
      categories: [
        for (final item in (json['categories'] as List? ?? []))
          if (item is Map && item['name'] is String) item['name'] as String,
      ],
      categorySlugs: [
        for (final item in (json['categories'] as List? ?? []))
          if (item is Map && item['slug'] is String) item['slug'] as String,
      ],
      variants: [
        for (final item in (json['variants'] as List? ?? []))
          if (item is Map<String, dynamic>) Variant.fromJson(item),
      ],
      images: [
        for (final item in (json['images'] as List? ?? []))
          if (item is Map && item['url'] is String) item['url'] as String,
      ],
      specs: [
        for (final item in (json['specs'] as List? ?? []))
          if (item is Map && item['name'] is String)
            (name: item['name'] as String, value: '${item['value'] ?? ''}${item['unit'] != null ? ' ${item['unit']}' : ''}'),
      ],
      inStock: json['inStock'] != false,
      stockQty: (json['stockQty'] as num?)?.toInt() ?? 0,
      related: [
        for (final item in (json['related'] as List? ?? []))
          if (item is Map<String, dynamic>) Product.fromJson(item),
      ],
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'slug': slug,
        'shortDescription': shortDescription,
        'description': description,
        'warrantyMonths': warrantyMonths,
        'brand': brandName == null ? null : {'id': brandSlug ?? '', 'name': brandName, 'slug': brandSlug},
        'categories': [
          for (var i = 0; i < categories.length; i++)
            {'name': categories[i], 'slug': i < categorySlugs.length ? categorySlugs[i] : ''},
        ],
        'variants': [
          for (final item in variants)
            {
              'id': item.id,
              'sku': item.sku,
              'name': item.name,
              'price': item.price,
              'compareAtPrice': item.compareAtPrice,
              'isDefault': item.isDefault,
            },
        ],
        'images': [
          for (final url in images) {'id': url, 'url': url, 'alt': null},
        ],
        'specs': [
          for (final spec in specs) {'name': spec.name, 'value': spec.value, 'unit': null},
        ],
        'inStock': inStock,
        'stockQty': stockQty,
        'related': [],
      };
}

class ShopCategory {
  const ShopCategory({required this.id, required this.name, required this.slug, this.imageUrl, this.parentId});

  final String id;
  final String name;
  final String slug;
  final String? imageUrl;
  final String? parentId;

  factory ShopCategory.fromJson(Map<String, dynamic> json) {
    return ShopCategory(
      id: json['id'] as String,
      name: json['name'] as String,
      slug: json['slug'] as String,
      imageUrl: json['imageUrl'] as String?,
      parentId: json['parentId'] as String?,
    );
  }
}

class CategoryRow {
  const CategoryRow({required this.slug, required this.title, required this.products});

  final String slug;
  final String title;
  final List<Product> products;
}

class PromoBanner {
  const PromoBanner({required this.image, this.href, this.alt});

  final String image;
  final String? href;
  final String? alt;
}

class HomeBlock {
  const HomeBlock({
    required this.type,
    this.title,
    this.categorySlug,
    this.body,
    this.items = const [],
  });

  final String type;
  final String? title;
  final String? categorySlug;
  final String? body;
  final List<PromoBanner> items;
}

class ShopResult {
  const ShopResult({required this.items, required this.total, required this.page, required this.perPage});

  final List<Product> items;
  final int total;
  final int page;
  final int perPage;

  bool get hasMore => page * perPage < total;
}

class CartItem {
  CartItem({
    required this.variantId,
    required this.productId,
    required this.name,
    required this.sku,
    required this.price,
    required this.quantity,
    required this.slug,
    this.imageUrl,
  });

  final String variantId;
  final String productId;
  final String name;
  final String sku;
  final double price;
  int quantity;
  final String slug;
  final String? imageUrl;

  double get lineTotal => price * quantity;

  Map<String, dynamic> toJson() => {
        'variantId': variantId,
        'productId': productId,
        'name': name,
        'sku': sku,
        'price': price,
        'quantity': quantity,
        'slug': slug,
        'imageUrl': imageUrl,
      };

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      variantId: json['variantId'] as String,
      productId: json['productId'] as String,
      name: json['name'] as String,
      sku: json['sku'] as String,
      price: _toDouble(json['price']),
      quantity: (json['quantity'] as num).toInt(),
      slug: json['slug'] as String,
      imageUrl: json['imageUrl'] as String?,
    );
  }

  Map<String, dynamic> toProductJson() => {
        'id': productId,
        'name': name,
        'slug': slug,
        'shortDescription': null,
        'description': null,
        'warrantyMonths': 0,
        'brand': null,
        'categories': [],
        'variants': [
          {'id': variantId, 'sku': sku, 'price': price, 'compareAtPrice': null, 'isDefault': true, 'name': null},
        ],
        'images': [
          if (imageUrl != null) {'id': variantId, 'url': imageUrl, 'alt': null},
        ],
        'specs': [],
        'inStock': true,
        'related': [],
      };

  factory CartItem.fromProduct(Product product, {int quantity = 1, Variant? variant}) {
    final chosen = variant ?? product.variant;
    if (chosen == null) {
      throw StateError('This product has no price yet');
    }
    return CartItem(
      variantId: chosen.id,
      productId: product.id,
      name: product.name,
      sku: chosen.sku,
      price: chosen.price,
      quantity: quantity,
      slug: product.slug,
      imageUrl: product.images.isEmpty ? null : product.images.first,
    );
  }
}

class AuthUser {
  const AuthUser({
    required this.id,
    required this.name,
    required this.kind,
    this.email,
    this.phone,
    this.permissions = const [],
  });

  final String id;
  final String name;
  final String kind;
  final String? email;
  final String? phone;
  final List<String> permissions;

  bool get isStaff => kind == 'STAFF';
  bool get isAdmin => isStaff;
  bool hasPermission(String slug) => permissions.contains('*') || permissions.contains(slug);
  bool get canWriteOrders => hasPermission('orders.write');
  bool get isOwner => hasPermission('users.write') || hasPermission('settings.write');

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'kind': kind,
        'email': email,
        'phone': phone,
        'permissions': permissions,
      };

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      id: json['id'] as String,
      name: json['name'] as String,
      kind: json['kind'] as String? ?? 'CUSTOMER',
      email: json['email'] as String?,
      phone: json['phone'] as String?,
      permissions: [
        for (final item in json['permissions'] as List? ?? const [])
          if (item is String) item,
      ],
    );
  }
}

class StaffAlert {
  const StaffAlert({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.createdAt,
    this.orderId,
    this.readAt,
  });

  final String id;
  final String type;
  final String title;
  final String body;
  final String? orderId;
  final DateTime? readAt;
  final DateTime createdAt;

  bool get unread => readAt == null;

  factory StaffAlert.fromJson(Map<String, dynamic> json) {
    return StaffAlert(
      id: json['id'] as String,
      type: json['type'] as String? ?? 'ORDER',
      title: json['title'] as String? ?? 'New order',
      body: json['body'] as String? ?? '',
      orderId: json['orderId'] as String?,
      readAt: DateTime.tryParse(json['readAt'] as String? ?? ''),
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
    );
  }
}

class AdminOverview {
  const AdminOverview({
    required this.orders,
    required this.pendingOrders,
    required this.products,
    required this.lowStock,
    required this.posSales,
    required this.posRevenue,
    required this.webRevenue,
    required this.recentOrders,
  });

  final int orders;
  final int pendingOrders;
  final int products;
  final int lowStock;
  final int posSales;
  final double posRevenue;
  final double webRevenue;
  final List<StoreOrder> recentOrders;

  factory AdminOverview.fromJson(Map<String, dynamic> json) {
    return AdminOverview(
      orders: (json['orders'] as num?)?.toInt() ?? 0,
      pendingOrders: (json['pendingOrders'] as num?)?.toInt() ?? 0,
      products: (json['products'] as num?)?.toInt() ?? 0,
      lowStock: (json['lowStock'] as num?)?.toInt() ?? 0,
      posSales: (json['posSales'] as num?)?.toInt() ?? 0,
      posRevenue: _toDouble(json['posRevenue']),
      webRevenue: _toDouble(json['webRevenue']),
      recentOrders: [
        for (final item in json['recentOrders'] as List? ?? [])
          if (item is Map<String, dynamic>) StoreOrder.fromJson(item),
      ],
    );
  }
}

class StoreOrder {
  const StoreOrder({
    required this.id,
    required this.orderNumber,
    required this.status,
    required this.total,
    required this.subtotal,
    required this.placedAt,
    required this.items,
    this.discount = 0,
    this.name,
    this.phone,
    this.email,
    this.notes,
    this.address,
    this.couponCode,
  });

  final String id;
  final String orderNumber;
  final String status;
  final double total;
  final double subtotal;
  final double discount;
  final DateTime placedAt;
  final String? name;
  final String? phone;
  final String? email;
  final String? notes;
  final String? couponCode;
  final Map<String, dynamic>? address;
  final List<({String name, int quantity, double total})> items;

  factory StoreOrder.fromJson(Map<String, dynamic> json) {
    final shipping = json['shippingAddress'];
    return StoreOrder(
      id: json['id'] as String,
      orderNumber: json['orderNumber'] as String,
      status: json['status'] as String,
      total: _toDouble(json['total']),
      subtotal: _toDouble(json['subtotal']),
      discount: _toDouble(json['discount']),
      placedAt: DateTime.tryParse(json['placedAt'] as String? ?? '') ?? DateTime.now(),
      name: json['name'] as String?,
      phone: json['phone'] as String?,
      email: json['email'] as String?,
      notes: json['customerNotes'] as String? ?? json['notes'] as String?,
      couponCode: json['coupon'] is Map ? json['coupon']['code'] as String? : null,
      address: shipping is Map<String, dynamic> ? shipping : null,
      items: [
        for (final item in (json['items'] as List? ?? []))
          if (item is Map)
            (
              name: item['name'] as String? ?? '',
              quantity: (item['quantity'] as num?)?.toInt() ?? 0,
              total: _toDouble(item['total']),
            ),
      ],
    );
  }
}

class ProductReview {
  const ProductReview({required this.id, required this.name, required this.rating, required this.comment, required this.createdAt});

  final String id;
  final String name;
  final int rating;
  final String comment;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'rating': rating,
        'comment': comment,
        'createdAt': createdAt.toIso8601String(),
      };

  factory ProductReview.fromJson(Map<String, dynamic> json) {
    return ProductReview(
      id: json['id'] as String,
      name: json['name'] as String,
      rating: (json['rating'] as num).toInt(),
      comment: json['comment'] as String,
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
    );
  }
}

class WarrantyCoverage {
  const WarrantyCoverage({
    required this.id,
    required this.serial,
    required this.status,
    required this.startDate,
    required this.endDate,
    required this.canClaim,
    required this.productName,
    this.openClaimStatus,
  });

  final String id;
  final String serial;
  final String status;
  final DateTime startDate;
  final DateTime endDate;
  final bool canClaim;
  final String productName;
  final String? openClaimStatus;

  factory WarrantyCoverage.fromJson(Map<String, dynamic> json) {
    final product = json['product'];
    final open = json['openClaim'];
    return WarrantyCoverage(
      id: json['id'] as String,
      serial: json['serial'] as String,
      status: json['status'] as String,
      startDate: DateTime.tryParse(json['startDate'] as String? ?? '') ?? DateTime.now(),
      endDate: DateTime.tryParse(json['endDate'] as String? ?? '') ?? DateTime.now(),
      canClaim: json['canClaim'] == true,
      productName: product is Map ? product['name'] as String? ?? 'Product' : 'Product',
      openClaimStatus: open is Map ? open['status'] as String? : null,
    );
  }
}

double _toDouble(Object? value) {
  if (value is num) return value.toDouble();
  return double.tryParse('$value') ?? 0;
}

String stripHtml(String? value) {
  if (value == null || value.isEmpty) return '';
  return value.replaceAll(RegExp(r'<[^>]*>'), ' ').replaceAll(RegExp(r'\s+'), ' ').trim();
}

String formatPrice(double value, [String symbol = '৳']) {
  final digits = value.round().toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]},');
  return '$symbol$digits';
}
