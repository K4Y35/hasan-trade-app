import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models.dart';
import '../open_link.dart';
import '../state/catalog_state.dart';
import '../theme.dart';
import '../widgets/api_error_panel.dart';
import '../widgets/product_card.dart';
import 'contact_screen.dart';
import 'product_screen.dart';
import 'services_screen.dart';
import 'warranty_screen.dart';

const _sortOptions = [
  ('name', 'Default'),
  ('latest', 'Latest'),
  ('price-asc', 'Price: low to high'),
  ('price-desc', 'Price: high to low'),
];

class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key, this.categorySlug, this.brandSlug, this.title, this.autofocus = false, this.query});

  final String? categorySlug;
  final String? brandSlug;
  final String? title;
  final bool autofocus;
  final String? query;

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  static const _priceMax = 699000.0;
  static const _perPage = 24;

  final controller = TextEditingController();
  final focus = FocusNode();
  Timer? debounce;
  int requestId = 0;

  List<Product> products = [];
  int total = 0;
  int page = 1;
  bool loading = true;
  bool loadingMore = false;
  String? error;
  String? category;
  String? brand;
  String sort = 'name';
  RangeValues price = const RangeValues(0, _priceMax);
  bool grid = true;

  @override
  void initState() {
    super.initState();
    category = widget.categorySlug;
    brand = widget.brandSlug;
    controller.text = widget.query ?? '';
    _load();
  }

  @override
  void dispose() {
    debounce?.cancel();
    controller.dispose();
    focus.dispose();
    super.dispose();
  }

  String get _sortLabel => _sortOptions.firstWhere((item) => item.$1 == sort, orElse: () => _sortOptions.first).$2;

  bool get _priceActive => price.start > 0 || price.end < _priceMax;

  int get _filterCount {
    var count = 0;
    if (category != null) count += 1;
    if (brand != null) count += 1;
    if (_priceActive) count += 1;
    if (controller.text.trim().isNotEmpty) count += 1;
    return count;
  }

  bool get _hasMore => products.length < total;

  ShopCategory? _categoryBySlug(CatalogState catalog, String? slug) {
    if (slug == null) return null;
    for (final item in catalog.categories) {
      if (item.slug == slug) return item;
    }
    return null;
  }

  ShopCategory? _familyParent(CatalogState catalog) {
    final current = _categoryBySlug(catalog, category);
    if (current == null) return null;
    if (current.parentId == null) return current;
    for (final item in catalog.categories) {
      if (item.id == current.parentId) return item;
    }
    return current;
  }

  Future<void> _load({bool more = false}) async {
    if (more && (loadingMore || !_hasMore)) return;
    final nextPage = more ? page + 1 : 1;
    final id = ++requestId;
    setState(() {
      if (more) {
        loadingMore = true;
      } else {
        loading = true;
        error = null;
      }
    });
    try {
      final result = await context.read<CatalogState>().search(
            q: controller.text,
            category: category,
            brand: brand,
            sort: sort,
            minPrice: price.start,
            maxPrice: price.end,
            page: nextPage,
            perPage: _perPage,
          );
      if (!mounted || id != requestId) return;
      setState(() {
        page = result.page;
        total = result.total;
        products = more ? [...products, ...result.items] : result.items;
      });
    } catch (err) {
      if (!mounted || id != requestId) return;
      setState(() {
        if (!more) {
          error = err.toString();
          products = [];
          total = 0;
        }
      });
      if (more && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not load more products. Try again.')));
      }
    } finally {
      if (mounted && id == requestId) {
        setState(() {
          loading = false;
          loadingMore = false;
        });
      }
    }
  }

  void _searchNow() {
    debounce?.cancel();
    FocusScope.of(context).unfocus();
    _load();
  }

  void _onQueryChanged(String value) {
    setState(() {});
    debounce?.cancel();
    debounce = Timer(const Duration(milliseconds: 450), () {
      if (mounted && controller.text == value) _load();
    });
  }

  void _selectCategory(String? slug) {
    setState(() => category = slug);
    _load();
  }

  void _clearFilters() {
    setState(() {
      category = null;
      brand = null;
      sort = 'name';
      price = const RangeValues(0, _priceMax);
      controller.clear();
    });
    _load();
  }

  Future<void> _openFilters() async {
    final catalog = context.read<CatalogState>();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) {
        var localCategory = category;
        var localBrand = brand;
        var localSort = sort;
        var localPrice = price;
        return StatefulBuilder(
          builder: (context, setSheet) {
            ShopCategory? selected;
            for (final item in catalog.categories) {
              if (item.slug == localCategory) selected = item;
            }
            ShopCategory? parent = selected;
            if (selected?.parentId != null) {
              for (final item in catalog.categories) {
                if (item.id == selected!.parentId) parent = item;
              }
            }
            final children = parent == null ? const <ShopCategory>[] : catalog.childrenOf(parent.id);
            return Padding(
              padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + MediaQuery.viewInsetsOf(context).bottom),
              child: SizedBox(
                height: MediaQuery.sizeOf(context).height * 0.82,
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Expanded(child: Text('Filters', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800))),
                        TextButton(onPressed: () => setSheet(() {
                          localCategory = null;
                          localBrand = null;
                          localSort = 'name';
                          localPrice = const RangeValues(0, _priceMax);
                        }), child: const Text('Reset')),
                      ],
                    ),
                    Expanded(
                      child: ListView(
                        children: [
                          const Text('Sort', style: TextStyle(fontWeight: FontWeight.w700)),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final option in _sortOptions)
                                ChoiceChip(
                                  label: Text(option.$2),
                                  selected: localSort == option.$1,
                                  onSelected: (_) => setSheet(() => localSort = option.$1),
                                ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Price  ${formatPrice(localPrice.start)} – ${formatPrice(localPrice.end)}',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          RangeSlider(
                            min: 0,
                            max: _priceMax,
                            divisions: 699,
                            values: localPrice,
                            labels: RangeLabels(formatPrice(localPrice.start), formatPrice(localPrice.end)),
                            onChanged: (value) => setSheet(() => localPrice = value),
                          ),
                          const Text('Categories', style: TextStyle(fontWeight: FontWeight.w700)),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              FilterChip(
                                label: const Text('All products'),
                                selected: localCategory == null,
                                onSelected: (_) => setSheet(() => localCategory = null),
                              ),
                              for (final item in catalog.parentCategories)
                                FilterChip(
                                  label: Text(item.name),
                                  selected: parent?.slug == item.slug,
                                  onSelected: (_) => setSheet(() => localCategory = localCategory == item.slug ? null : item.slug),
                                ),
                            ],
                          ),
                          if (children.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            Text(parent?.name ?? 'Types', style: const TextStyle(fontWeight: FontWeight.w700)),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                for (final item in children)
                                  FilterChip(
                                    label: Text(item.name),
                                    selected: localCategory == item.slug,
                                    onSelected: (_) => setSheet(() => localCategory = localCategory == item.slug ? parent?.slug : item.slug),
                                  ),
                              ],
                            ),
                          ],
                          if (catalog.brands.isNotEmpty) ...[
                            const SizedBox(height: 16),
                            const Text('Brands', style: TextStyle(fontWeight: FontWeight.w700)),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                for (final item in catalog.brands)
                                  FilterChip(
                                    label: Text(item.name),
                                    selected: localBrand == item.slug,
                                    onSelected: (_) => setSheet(() => localBrand = localBrand == item.slug ? null : item.slug),
                                  ),
                              ],
                            ),
                          ],
                          const SizedBox(height: 12),
                        ],
                      ),
                    ),
                    FilledButton(
                      onPressed: () {
                        setState(() {
                          category = localCategory;
                          brand = localBrand;
                          sort = localSort;
                          price = localPrice;
                        });
                        Navigator.pop(context);
                        _load();
                      },
                      child: const Text('Show matching products'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogState>();
    final selected = _categoryBySlug(catalog, category);
    final parent = _familyParent(catalog);
    final children = parent == null ? const <ShopCategory>[] : catalog.childrenOf(parent.id);
    final title = widget.title ?? selected?.name ?? (controller.text.trim().isEmpty ? 'Shop' : 'Search');
    String? brandName;
    for (final item in catalog.brands) {
      if (item.slug == brand) brandName = item.name;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          IconButton(
            tooltip: grid ? 'Show as list' : 'Show as grid',
            onPressed: () => setState(() => grid = !grid),
            icon: Icon(grid ? Icons.view_list_outlined : Icons.grid_view_outlined),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: controller,
              focusNode: focus,
              autofocus: widget.autofocus,
              textInputAction: TextInputAction.search,
              onChanged: _onQueryChanged,
              onSubmitted: (_) => _searchNow(),
              decoration: InputDecoration(
                labelText: 'Search the shop',
                hintText: 'ACs, generators, Gree, CCTV…',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: controller.text.isEmpty
                    ? IconButton(onPressed: _searchNow, icon: const Icon(Icons.arrow_forward), tooltip: 'Search')
                    : IconButton(
                        onPressed: () {
                          controller.clear();
                          _load();
                          setState(() {});
                        },
                        icon: const Icon(Icons.close),
                        tooltip: 'Clear search',
                      ),
              ),
            ),
          ),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: const Text('All'),
                    selected: category == null,
                    onSelected: (_) => _selectCategory(null),
                  ),
                ),
                for (final item in catalog.parentCategories)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(item.name),
                      selected: parent?.slug == item.slug,
                      onSelected: (_) => _selectCategory(parent?.slug == item.slug && category == item.slug ? null : item.slug),
                    ),
                  ),
              ],
            ),
          ),
          if (children.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    for (final item in children)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(item.name),
                          selected: category == item.slug,
                          onSelected: (_) => _selectCategory(category == item.slug ? parent?.slug : item.slug),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 8, 4),
            child: Row(
              children: [
                Expanded(
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      loading ? 'Searching…' : (total == 0 ? 'No products found' : 'Showing ${products.length} of $total'),
                      style: const TextStyle(color: HtColors.muted, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
                PopupMenuButton<String>(
                  tooltip: 'Sort products',
                  initialValue: sort,
                  onSelected: (value) {
                    setState(() => sort = value);
                    _load();
                  },
                  itemBuilder: (context) => [
                    for (final option in _sortOptions)
                      PopupMenuItem(value: option.$1, child: Text(option.$2)),
                  ],
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                    child: Row(
                      children: [
                        const Icon(Icons.sort, size: 18, color: HtColors.primary),
                        const SizedBox(width: 4),
                        Text(_sortLabel, style: const TextStyle(fontWeight: FontWeight.w700, color: HtColors.primary)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Badge(
                  isLabelVisible: _filterCount > 0,
                  backgroundColor: HtColors.secondary,
                  label: Text('$_filterCount'),
                  child: FilledButton.tonal(
                    onPressed: _openFilters,
                    style: FilledButton.styleFrom(minimumSize: const Size(40, 40), padding: const EdgeInsets.symmetric(horizontal: 12)),
                    child: const Text('Filters'),
                  ),
                ),
              ],
            ),
          ),
          if (_filterCount > 0)
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
                children: [
                  if (controller.text.trim().isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: InputChip(
                        label: Text('“${controller.text.trim()}”'),
                        onDeleted: () {
                          controller.clear();
                          _load();
                          setState(() {});
                        },
                      ),
                    ),
                  if (selected != null)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: InputChip(label: Text(selected.name), onDeleted: () => _selectCategory(null)),
                    ),
                  if (brandName != null)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: InputChip(label: Text(brandName), onDeleted: () {
                        setState(() => brand = null);
                        _load();
                      }),
                    ),
                  if (_priceActive)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: InputChip(
                        label: Text('${formatPrice(price.start)} – ${formatPrice(price.end)}'),
                        onDeleted: () {
                          setState(() => price = const RangeValues(0, _priceMax));
                          _load();
                        },
                      ),
                    ),
                  ActionChip(label: const Text('Clear all'), onPressed: _clearFilters),
                ],
              ),
            ),
          Expanded(child: _body()),
        ],
      ),
    );
  }

  Widget _body() {
    if (loading && products.isEmpty) {
      return const _ShopSkeleton();
    }
    if (error != null && products.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(24),
        children: [
          ApiErrorPanel(message: error!),
          const SizedBox(height: 12),
          OutlinedButton(onPressed: _load, child: const Text('Try again')),
        ],
      );
    }
    if (products.isEmpty) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(32, 48, 32, 32),
        children: [
          const Icon(Icons.search_off, size: 48, color: HtColors.muted),
          const SizedBox(height: 12),
          const Text('No products match these filters', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
          const SizedBox(height: 6),
          const Text('Try another search, a wider price range, or clear the filters.', textAlign: TextAlign.center, style: TextStyle(color: HtColors.muted, height: 1.4)),
          const SizedBox(height: 16),
          FilledButton(onPressed: _clearFilters, child: const Text('Clear filters')),
        ],
      );
    }

    return RefreshIndicator(
      onRefresh: _load,
      child: CustomScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          if (grid)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.62,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) => ProductCard(product: products[index]),
                  childCount: products.length,
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              sliver: SliverList.separated(
                itemCount: products.length,
                separatorBuilder: (context, index) => const SizedBox(height: 10),
                itemBuilder: (context, index) => ProductListTile(product: products[index]),
              ),
            ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
              child: _hasMore
                  ? OutlinedButton(
                      onPressed: loadingMore ? null : () => _load(more: true),
                      child: Text(loadingMore ? 'Loading more…' : 'Load more products'),
                    )
                  : Text(
                      total == 1 ? 'That’s the only match.' : 'All $total products are shown.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: HtColors.muted),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ShopSkeleton extends StatelessWidget {
  const _ShopSkeleton();

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      itemCount: 6,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.62,
      ),
      itemBuilder: (context, index) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: HtColors.line),
          ),
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: Container(decoration: BoxDecoration(color: HtColors.bg, borderRadius: BorderRadius.circular(12)))),
              const SizedBox(height: 12),
              Container(height: 10, width: 64, color: HtColors.bg),
              const SizedBox(height: 8),
              Container(height: 14, width: double.infinity, color: HtColors.bg),
              const SizedBox(height: 8),
              Container(height: 14, width: 80, color: HtColors.bg),
            ],
          ),
        );
      },
    );
  }
}

void openCatalogHref(BuildContext context, String? href) {
  final target = href?.trim() ?? '';
  if (target.isEmpty || target == '/shop') {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ShopScreen()));
    return;
  }
  if (target.startsWith('http')) {
    openLink(target);
    return;
  }
  if (target.startsWith('/product/')) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => ProductScreen(slug: target.split('/').last)));
    return;
  }
  if (target.startsWith('/services')) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ServicesScreen()));
    return;
  }
  if (target.startsWith('/contact')) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ContactScreen()));
    return;
  }
  if (target.startsWith('/warranty')) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const WarrantyScreen()));
    return;
  }
  final uri = Uri.parse(target.startsWith('/') ? 'https://hasantrade.local$target' : target);
  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => ShopScreen(
        categorySlug: uri.queryParameters['category'],
        brandSlug: uri.queryParameters['brand'],
        query: uri.queryParameters['q'],
        title: uri.queryParameters['category'] ?? uri.queryParameters['brand'],
      ),
    ),
  );
}
