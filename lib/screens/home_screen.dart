import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config.dart';
import '../models.dart';
import '../open_link.dart';
import '../state/catalog_state.dart';
import '../theme.dart';
import '../widgets/api_error_panel.dart';
import '../widgets/product_card.dart';
import 'compare_screen.dart';
import 'contact_screen.dart';
import 'product_screen.dart';
import 'services_screen.dart';
import 'shop_screen.dart';
import 'wishlist_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final page = PageController();
  Timer? timer;
  int heroIndex = 0;
  int armedCount = 0;
  String arrivalsTab = 'all';

  @override
  void dispose() {
    timer?.cancel();
    page.dispose();
    super.dispose();
  }

  void _armHero(int count) {
    if (armedCount == count) return;
    armedCount = count;
    timer?.cancel();
    if (count < 2) return;
    timer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!page.hasClients) return;
      final next = (heroIndex + 1) % count;
      page.animateToPage(next, duration: const Duration(milliseconds: 420), curve: Curves.easeOut);
    });
  }

  void _openHref(String? href) {
    openCatalogHref(context, href);
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogState>();
    final store = catalog.store;
    if (catalog.hero.isNotEmpty) _armHero(catalog.hero.length);

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: catalog.load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          children: [
            Row(
              children: [
                Image.asset('assets/logo.png', height: 36, errorBuilder: (context, error, stackTrace) => const Icon(Icons.storefront, color: HtColors.primary)),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(store.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: HtColors.ink)),
                      Text(store.tagline ?? 'Electronics & home appliances', style: const TextStyle(color: HtColors.muted, fontSize: 12)),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Wishlist',
                  onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const WishlistScreen())),
                  icon: const Icon(Icons.favorite_border),
                ),
                IconButton(
                  tooltip: 'Compare',
                  onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CompareScreen())),
                  icon: const Icon(Icons.compare_arrows),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              readOnly: true,
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ShopScreen(autofocus: true))),
              decoration: const InputDecoration(
                hintText: 'Search ACs, generators, TVs…',
                prefixIcon: Icon(Icons.search),
              ),
            ),
            if (catalog.loading) const Padding(padding: EdgeInsets.only(top: 48), child: Center(child: CircularProgressIndicator())),
            if (catalog.error != null) ...[
              const SizedBox(height: 24),
              ApiErrorPanel(message: catalog.error!),
            ],
            if (!catalog.loading && catalog.error == null) ...[
              if (catalog.hero.isNotEmpty) ...[
                const SizedBox(height: 16),
                SizedBox(
                  height: 210,
                  child: PageView.builder(
                    controller: page,
                    itemCount: catalog.hero.length,
                    onPageChanged: (value) => setState(() => heroIndex = value),
                    itemBuilder: (context, index) => _HeroCard(slide: catalog.hero[index]),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              const _TrustRow(),
              const SizedBox(height: 16),
              const _StatsGrid(),
              ..._merch(catalog),
              if (catalog.brands.isNotEmpty) ...[
                const SizedBox(height: 28),
                const Text('Authorized partner brands', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: HtColors.ink)),
                const SizedBox(height: 12),
                SizedBox(
                  height: 64,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: catalog.brands.length,
                    separatorBuilder: (context, index) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final brand = catalog.brands[index];
                      return _BrandTile(brand: brand);
                    },
                  ),
                ),
              ],
              const SizedBox(height: 28),
              const Text('Installation & technical servicing', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: HtColors.ink)),
              const SizedBox(height: 6),
              const Text('Book a technician, pick up parts, or get a same-day estimate from the showroom team.', style: TextStyle(color: HtColors.muted, height: 1.4)),
              const SizedBox(height: 12),
              for (final item in AppConfig.serviceTeasers)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: HtColors.line)),
                    tileColor: Colors.white,
                    leading: Icon(item.$3 == 'parts' ? Icons.settings_outlined : Icons.handyman_outlined, color: HtColors.primary),
                    title: Text(item.$1, style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text(item.$2),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      if (item.$3 == 'parts') {
                        Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ShopScreen(categorySlug: 'ac-spare-parts', title: 'Spare parts')));
                      } else {
                        Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ServicesScreen()));
                      }
                    },
                  ),
                ),
              const SizedBox(height: 20),
              const Text('Institutional clients', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: HtColors.ink)),
              const SizedBox(height: 6),
              const Text('Hospitals, hotels and campuses across greater Sylhet trust this showroom for HVAC, generators and maintenance.', style: TextStyle(color: HtColors.muted, height: 1.4)),
              const SizedBox(height: 12),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 1.7,
                children: [
                  for (final client in AppConfig.clients)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: HtColors.line)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(client.$2.toUpperCase(), style: const TextStyle(color: HtColors.muted, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 0.8)),
                          const SizedBox(height: 6),
                          Text(client.$1, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, height: 1.25)),
                        ],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 24),
              _ShowroomCard(store: store),
            ],
          ],
        ),
      ),
    );
  }

  List<Widget> _merch(CatalogState catalog) {
    final fromCms = catalog.blocks.where((item) => item.type != 'HERO' && item.type != 'BRANDS').toList();
    if (fromCms.isEmpty) {
      return [
        const SizedBox(height: 24),
        _CategoryGrid(categories: catalog.parentCategories),
        const SizedBox(height: 24),
        ..._arrivals(catalog),
        for (final row in catalog.rows.take(4))
          if (row.products.isNotEmpty) ..._row(row),
      ];
    }
    return [
      for (final block in fromCms) ..._block(catalog, block),
    ];
  }

  List<Widget> _block(CatalogState catalog, HomeBlock block) {
    if (block.type == 'FEATURED_CATEGORIES') {
      return [
        const SizedBox(height: 24),
        Text(block.title?.trim().isNotEmpty == true ? block.title! : 'Shop by category', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: HtColors.ink)),
        const SizedBox(height: 12),
        _CategoryGrid(categories: catalog.parentCategories),
      ];
    }
    if (block.type == 'BANNERS' && block.items.isNotEmpty) {
      return [
        const SizedBox(height: 16),
        for (final item in block.items)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Material(
              color: HtColors.ink,
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => _openHref(item.href ?? '/shop'),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: SizedBox(
                    height: 140,
                    width: double.infinity,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        CachedNetworkImage(imageUrl: item.image, fit: BoxFit.cover),
                        Align(
                          alignment: Alignment.bottomLeft,
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Text(item.alt ?? 'Explore', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ];
    }
    if (block.type == 'CUSTOM_HTML' && stripHtml(block.body).isNotEmpty) {
      return [
        const SizedBox(height: 24),
        if (block.title != null) Text(block.title!, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: HtColors.ink)),
        const SizedBox(height: 8),
        Text(stripHtml(block.body), style: const TextStyle(height: 1.45, color: HtColors.ink)),
      ];
    }
    if (block.type == 'FEATURED_PRODUCTS' && (block.categorySlug == null || block.categorySlug!.isEmpty)) {
      return [const SizedBox(height: 24), ..._arrivals(catalog, title: block.title)];
    }
    if (block.type == 'FEATURED_PRODUCTS') {
      CategoryRow? row;
      for (final item in catalog.rows) {
        if (item.slug == block.categorySlug) row = item;
      }
      if (row == null || row.products.isEmpty) return const [];
      return _row(row, title: block.title);
    }
    return const [];
  }

  List<Widget> _arrivals(CatalogState catalog, {String? title}) {
    final tabs = [
      ('all', 'All', catalog.featured),
      for (final row in catalog.rows)
        if (row.products.isNotEmpty) (row.slug, row.title, row.products),
    ];
    if (tabs.every((item) => item.$3.isEmpty)) return const [];
    final current = tabs.firstWhere((item) => item.$1 == arrivalsTab, orElse: () => tabs.first);
    return [
      Text(title?.trim().isNotEmpty == true ? title! : 'New arrivals in store', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: HtColors.ink)),
      const SizedBox(height: 10),
      SizedBox(
        height: 40,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: tabs.length,
          separatorBuilder: (context, index) => const SizedBox(width: 8),
          itemBuilder: (context, index) {
            final tab = tabs[index];
            return ChoiceChip(
              label: Text(tab.$2),
              selected: current.$1 == tab.$1,
              onSelected: (_) => setState(() => arrivalsTab = tab.$1),
            );
          },
        ),
      ),
      const SizedBox(height: 12),
      ProductGrid(products: current.$3.take(8).toList()),
    ];
  }

  List<Widget> _row(CategoryRow row, {String? title}) {
    return [
      const SizedBox(height: 28),
      Row(
        children: [
          Expanded(child: Text(title?.trim().isNotEmpty == true ? title! : row.title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: HtColors.ink))),
          TextButton(
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ShopScreen(categorySlug: row.slug, title: row.title))),
            child: const Text('See all'),
          ),
        ],
      ),
      const SizedBox(height: 8),
      ProductGrid(products: row.products.take(4).toList()),
    ];
  }
}

class _CategoryGrid extends StatelessWidget {
  const _CategoryGrid({required this.categories});
  final List<ShopCategory> categories;

  @override
  Widget build(BuildContext context) {
    if (categories.isEmpty) return const SizedBox.shrink();
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: categories.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 1.15,
      ),
      itemBuilder: (context, index) {
        final category = categories[index];
        return Material(
          color: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: HtColors.line)),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ShopScreen(categorySlug: category.slug, title: category.name))),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  Expanded(
                    child: category.imageUrl == null
                        ? const Icon(Icons.category_outlined, color: HtColors.muted, size: 36)
                        : CachedNetworkImage(imageUrl: category.imageUrl!, fit: BoxFit.contain),
                  ),
                  const SizedBox(height: 8),
                  Text(category.name, maxLines: 2, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _BrandTile extends StatelessWidget {
  const _BrandTile({required this.brand});
  final Brand brand;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: const BorderSide(color: HtColors.line)),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ShopScreen(brandSlug: brand.slug, title: brand.name))),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: brand.logoUrl == null
              ? Center(child: Text(brand.name, style: const TextStyle(fontWeight: FontWeight.w700)))
              : CachedNetworkImage(imageUrl: brand.logoUrl!, fit: BoxFit.contain),
        ),
      ),
    );
  }
}

class _StatsGrid extends StatelessWidget {
  const _StatsGrid();

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      childAspectRatio: 2.1,
      children: [
        for (final item in AppConfig.stats)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: HtColors.line)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.$1, style: const TextStyle(color: HtColors.primary, fontWeight: FontWeight.w800, fontSize: 22)),
                Text(item.$2, style: const TextStyle(color: HtColors.muted, fontSize: 12)),
              ],
            ),
          ),
      ],
    );
  }
}

class _ShowroomCard extends StatelessWidget {
  const _ShowroomCard({required this.store});
  final Store store;

  @override
  Widget build(BuildContext context) {
    final phone = store.phone ?? AppConfig.phone;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: HtColors.ink, borderRadius: BorderRadius.circular(20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('SHOWROOM', style: TextStyle(color: HtColors.accent, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1)),
          const SizedBox(height: 8),
          const Text('Visit us in Mirabazar, Sylhet', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800, height: 1.2)),
          const SizedBox(height: 8),
          Text(store.address ?? AppConfig.address, style: const TextStyle(color: Colors.white70, height: 1.4)),
          const SizedBox(height: 4),
          Text(store.hours ?? AppConfig.hours, style: const TextStyle(color: Colors.white60, fontSize: 13)),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => callPhone(phone),
            style: FilledButton.styleFrom(backgroundColor: HtColors.primary, foregroundColor: Colors.white),
            child: Text('Call $phone'),
          ),
          const SizedBox(height: 8),
          FilledButton.tonal(
            onPressed: () => openWhatsApp(store.whatsapp),
            child: const Text('WhatsApp'),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: () => openLink(AppConfig.mapsHref),
            style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: const BorderSide(color: Colors.white24)),
            child: const Text('Get directions'),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ContactScreen())),
            child: const Text('Contact the showroom', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.slide});
  final HeroSlide slide;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: Material(
        color: HtColors.primaryDark,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ProductScreen(slug: slide.slug))),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(slide.title.toUpperCase(), style: const TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1)),
                      const SizedBox(height: 8),
                      Text(slide.productName, maxLines: 3, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800, height: 1.2)),
                      const Spacer(),
                      Text(slide.price > 0 ? formatPrice(slide.price) : 'Call for price', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16)),
                    ],
                  ),
                ),
                if (slide.image != null)
                  SizedBox(width: 120, child: CachedNetworkImage(imageUrl: slide.image!, fit: BoxFit.contain)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TrustRow extends StatelessWidget {
  const _TrustRow();

  @override
  Widget build(BuildContext context) {
    const items = [
      (Icons.local_shipping_outlined, 'Cash on delivery', 'Pay when it arrives'),
      (Icons.verified_outlined, 'Genuine brands', 'Authorized OEM stock'),
      (Icons.verified_user_outlined, 'Warranty', 'Installation & after-sales'),
      (Icons.headset_mic_outlined, 'Specialists', 'Call the showroom'),
    ];
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final item in items)
          Container(
            width: (MediaQuery.sizeOf(context).width - 40) / 2,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: HtColors.line)),
            child: Row(
              children: [
                Icon(item.$1, color: HtColors.primary, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.$2, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                      Text(item.$3, style: const TextStyle(color: HtColors.muted, fontSize: 11)),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
