import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models.dart';
import '../state/cart_state.dart';
import '../state/saved_state.dart';
import '../theme.dart';
import 'product_screen.dart';
import 'shop_screen.dart';

class CompareScreen extends StatelessWidget {
  const CompareScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final items = context.watch<SavedState>().compare;
    final specNames = <String>{
      for (final product in items)
        for (final spec in product.specs) spec.name,
    }.toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Compare'),
        actions: [
          if (items.isNotEmpty)
            TextButton(onPressed: () => context.read<SavedState>().clearCompare(), child: const Text('Clear all')),
        ],
      ),
      body: items.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.compare_arrows, size: 48, color: HtColors.muted),
                    const SizedBox(height: 12),
                    const Text('Nothing to compare', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
                    const SizedBox(height: 6),
                    const Text('Add up to 4 products from a product page.', textAlign: TextAlign.center, style: TextStyle(color: HtColors.muted)),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ShopScreen())),
                      child: const Text('Browse shop'),
                    ),
                  ],
                ),
              ),
            )
          : SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              child: SingleChildScrollView(
                child: Table(
                  defaultColumnWidth: const FixedColumnWidth(200),
                  columnWidths: {
                    0: const FixedColumnWidth(120),
                    for (var i = 1; i <= items.length; i++) i: const FixedColumnWidth(200),
                  },
                  border: TableBorder.all(color: HtColors.line, borderRadius: BorderRadius.circular(16)),
                  children: [
                    TableRow(
                      decoration: const BoxDecoration(color: Colors.white),
                      children: [
                        const _HeadCell(label: ''),
                        for (final product in items) _ProductHead(product: product),
                      ],
                    ),
                    _row('Brand', [for (final item in items) item.brandName ?? '—']),
                    _row('SKU', [for (final item in items) item.sku?.isNotEmpty == true ? item.sku! : '—']),
                    _row('Price', [for (final item in items) item.hasPrice ? formatPrice(item.variant!.price) : 'Call for price']),
                    _row('Stock', [for (final item in items) item.inStock ? 'In stock' : 'Out of stock']),
                    _row('Warranty', [for (final item in items) item.warrantyMonths > 0 ? '${item.warrantyMonths} months' : '—']),
                    _row('Category', [for (final item in items) item.categories.join(', ').isEmpty ? '—' : item.categories.join(', ')]),
                    for (final name in specNames)
                      _row(name, [
                        for (final item in items) _specValue(item, name),
                      ]),
                    TableRow(
                      children: [
                        const _Cell(text: ''),
                        for (final product in items)
                          Padding(
                            padding: const EdgeInsets.all(8),
                            child: Column(
                              children: [
                                FilledButton(
                                  onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ProductScreen(slug: product.slug))),
                                  child: const Text('View'),
                                ),
                                const SizedBox(height: 8),
                                OutlinedButton(
                                  onPressed: product.canBuy
                                      ? () async {
                                          await context.read<CartState>().add(product);
                                          if (context.mounted) {
                                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Added to cart')));
                                          }
                                        }
                                      : null,
                                  child: Text(product.hasPrice ? 'Add to cart' : 'Call for price'),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  String _specValue(Product item, String name) {
    for (final spec in item.specs) {
      if (spec.name == name) return spec.value;
    }
    return '—';
  }

  TableRow _row(String label, List<String> values) {
    return TableRow(
      children: [
        _Cell(text: label, muted: true),
        for (final value in values) _Cell(text: value),
      ],
    );
  }
}

class _HeadCell extends StatelessWidget {
  const _HeadCell({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Text(label, style: const TextStyle(color: HtColors.muted, fontWeight: FontWeight.w700)),
    );
  }
}

class _ProductHead extends StatelessWidget {
  const _ProductHead({required this.product});
  final Product product;

  @override
  Widget build(BuildContext context) {
    final image = product.images.isEmpty ? null : product.images.first;
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: IconButton(
              tooltip: 'Remove from compare',
              onPressed: () => context.read<SavedState>().toggleCompare(product),
              icon: const Icon(Icons.close),
            ),
          ),
          SizedBox(
            height: 88,
            child: image == null ? const Icon(Icons.image_outlined, color: HtColors.muted) : CachedNetworkImage(imageUrl: image, fit: BoxFit.contain),
          ),
          const SizedBox(height: 8),
          Text(product.name, maxLines: 3, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({required this.text, this.muted = false});
  final String text;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Text(text, style: TextStyle(color: muted ? HtColors.muted : HtColors.ink, fontWeight: muted ? FontWeight.w600 : FontWeight.w500)),
    );
  }
}
