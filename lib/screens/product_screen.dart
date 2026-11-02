import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../config.dart';
import '../models.dart';
import '../open_link.dart';
import '../state/auth_state.dart';
import '../state/cart_state.dart';
import '../state/catalog_state.dart';
import '../state/saved_state.dart';
import '../theme.dart';
import '../widgets/product_card.dart';
import 'checkout_screen.dart';
import 'compare_screen.dart';
import 'shop_screen.dart';

class ProductScreen extends StatefulWidget {
  const ProductScreen({super.key, required this.slug});
  final String slug;

  @override
  State<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen> {
  Product? product;
  String? error;
  bool loading = true;
  int qty = 1;
  int imageIndex = 0;
  Variant? selected;
  int tab = 0;
  final gallery = PageController();

  final reviewName = TextEditingController();
  final reviewComment = TextEditingController();
  int reviewRating = 5;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final user = context.read<AuthState>().user;
      if (user != null && reviewName.text.isEmpty) reviewName.text = user.name;
    });
    _load();
  }

  @override
  void dispose() {
    gallery.dispose();
    reviewName.dispose();
    reviewComment.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final result = await context.read<CatalogState>().product(widget.slug);
      if (mounted) {
        setState(() {
          product = result;
          selected = result.variant;
        });
      }
    } catch (err) {
      if (mounted) setState(() => error = err.toString());
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  int _maxQty(Product item) {
    final stock = item.stockQty > 0 ? item.stockQty : 12;
    return stock.clamp(1, 20);
  }

  Future<void> _addToCart(Product item, Variant? variant, {bool buyNow = false}) async {
    await context.read<CartState>().add(item, quantity: qty, variant: variant);
    if (!mounted) return;
    if (buyNow) {
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CheckoutScreen()));
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Added to cart')));
  }

  @override
  Widget build(BuildContext context) {
    final item = product;
    final variant = selected ?? item?.variant;
    final price = variant?.price ?? 0;
    final compare = variant?.compareAtPrice;
    final canBuy = item != null && item.canBuy;
    final callForPrice = item != null && !item.hasPrice;
    final saved = item == null ? false : context.watch<SavedState>().isWishlisted(item.id);
    final compared = item == null ? false : context.watch<SavedState>().isCompared(item.id);
    final reviews = context.watch<SavedState>().reviewsFor(widget.slug);
    final store = context.watch<CatalogState>().store;
    final maxQty = item == null ? 1 : _maxQty(item);

    return Scaffold(
      appBar: AppBar(
        title: Text(item?.name ?? 'Product'),
        actions: [
          if (item != null) ...[
            IconButton(
              tooltip: saved ? 'Remove from wishlist' : 'Add to wishlist',
              onPressed: () => context.read<SavedState>().toggleWishlist(item),
              icon: Icon(saved ? Icons.favorite : Icons.favorite_border),
            ),
            IconButton(
              tooltip: compared ? 'Remove from compare' : 'Compare',
              onPressed: () async {
                final message = await context.read<SavedState>().toggleCompare(item);
                if (!context.mounted) return;
                if (message != null) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
                  return;
                }
                final nowCompared = context.read<SavedState>().isCompared(item.id);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(nowCompared ? 'Added to compare' : 'Removed from compare'),
                    action: nowCompared
                        ? SnackBarAction(
                            label: 'View',
                            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CompareScreen())),
                          )
                        : null,
                  ),
                );
              },
              icon: Icon(compared ? Icons.compare_arrows : Icons.compare_arrows_outlined),
            ),
            IconButton(
              tooltip: 'Share',
              onPressed: () => SharePlus.instance.share(ShareParams(text: '${item.name} — ${price > 0 ? formatPrice(price) : 'Call for price'} from Hasan Trade')),
              icon: const Icon(Icons.share_outlined),
            ),
          ],
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : error != null
              ? Center(child: Text(error!))
              : item == null
                  ? const SizedBox.shrink()
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                      children: [
                        AspectRatio(
                          aspectRatio: 1.05,
                          child: DecoratedBox(
                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: HtColors.line)),
                            child: item.images.isEmpty
                                ? const Icon(Icons.image_outlined, size: 64, color: HtColors.muted)
                                : PageView.builder(
                                    controller: gallery,
                                    itemCount: item.images.length,
                                    onPageChanged: (value) => setState(() => imageIndex = value),
                                    itemBuilder: (context, index) => Padding(
                                      padding: const EdgeInsets.all(12),
                                      child: CachedNetworkImage(imageUrl: item.images[index], fit: BoxFit.contain),
                                    ),
                                  ),
                          ),
                        ),
                        if (item.images.length > 1)
                          Padding(
                            padding: const EdgeInsets.only(top: 10),
                            child: SizedBox(
                              height: 64,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemCount: item.images.length,
                                separatorBuilder: (context, index) => const SizedBox(width: 8),
                                itemBuilder: (context, index) {
                                  final selectedThumb = index == imageIndex;
                                  return InkWell(
                                    onTap: () {
                                      gallery.animateToPage(index, duration: const Duration(milliseconds: 220), curve: Curves.easeOut);
                                      setState(() => imageIndex = index);
                                    },
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(color: selectedThumb ? HtColors.primary : HtColors.line, width: selectedThumb ? 2 : 1),
                                        color: Colors.white,
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.all(6),
                                        child: CachedNetworkImage(imageUrl: item.images[index], width: 52, height: 52, fit: BoxFit.contain),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: canBuy ? const Color(0xFFECFDF5) : (callForPrice ? const Color(0xFFFFF7ED) : HtColors.bg),
                                borderRadius: BorderRadius.circular(99),
                              ),
                              child: Text(
                                canBuy ? 'In stock' : (callForPrice ? 'Call for price' : 'Out of stock'),
                                style: TextStyle(
                                  color: canBuy ? const Color(0xFF047857) : (callForPrice ? HtColors.secondary : HtColors.muted),
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            if (item.brandName != null && item.brandSlug != null)
                              ActionChip(
                                label: Text(item.brandName!),
                                onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ShopScreen(brandSlug: item.brandSlug, title: item.brandName))),
                              ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(item.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: HtColors.ink, height: 1.2)),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Text(
                              price > 0 ? formatPrice(price) : 'Call for price',
                              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: HtColors.primary),
                            ),
                            if (compare != null && compare > price) ...[
                              const SizedBox(width: 8),
                              Text(formatPrice(compare), style: const TextStyle(decoration: TextDecoration.lineThrough, color: HtColors.muted)),
                              const SizedBox(width: 8),
                              Text('Save ${formatPrice(compare - price)}', style: const TextStyle(color: HtColors.secondary, fontWeight: FontWeight.w700, fontSize: 13)),
                            ],
                          ],
                        ),
                        if (item.variants.length > 1) ...[
                          const SizedBox(height: 16),
                          const Text('Options', style: TextStyle(fontWeight: FontWeight.w800)),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            children: [
                              for (final option in item.variants)
                                ChoiceChip(
                                  label: Text(option.name?.isNotEmpty == true ? option.name! : option.sku),
                                  selected: variant?.id == option.id,
                                  onSelected: (_) => setState(() => selected = option),
                                ),
                            ],
                          ),
                        ],
                        if (stripHtml(item.shortDescription).isNotEmpty) ...[
                          const SizedBox(height: 16),
                          Text(stripHtml(item.shortDescription), style: const TextStyle(color: HtColors.ink, height: 1.45)),
                        ],
                        const SizedBox(height: 16),
                        _metaRow('SKU', variant?.sku ?? '—'),
                        if (item.categories.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(width: 100, child: Text('Categories', style: TextStyle(color: HtColors.muted))),
                                Expanded(
                                  child: Wrap(
                                    spacing: 6,
                                    children: [
                                      for (var i = 0; i < item.categories.length; i++)
                                        ActionChip(
                                          visualDensity: VisualDensity.compact,
                                          label: Text(item.categories[i]),
                                          onPressed: () => Navigator.of(context).push(
                                            MaterialPageRoute(
                                              builder: (_) => ShopScreen(
                                                categorySlug: i < item.categorySlugs.length ? item.categorySlugs[i] : null,
                                                title: item.categories[i],
                                              ),
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        if (item.brandName != null)
                          _metaRow('Brand', item.brandName!),
                        if (item.warrantyMonths > 0) _metaRow('Warranty', '${item.warrantyMonths} months'),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            TextButton(onPressed: () => callPhone(store.phone ?? AppConfig.phone), child: Text('Call ${store.phone ?? AppConfig.phone}')),
                            TextButton(onPressed: () => openWhatsApp(store.whatsapp), child: const Text('WhatsApp enquiry')),
                          ],
                        ),
                        const SizedBox(height: 8),
                        SegmentedButton<int>(
                          segments: const [
                            ButtonSegment(value: 0, label: Text('Details')),
                            ButtonSegment(value: 1, label: Text('Specs')),
                            ButtonSegment(value: 2, label: Text('Reviews')),
                          ],
                          selected: {tab},
                          onSelectionChanged: (value) => setState(() => tab = value.first),
                        ),
                        const SizedBox(height: 12),
                        if (tab == 0)
                          Text(
                            stripHtml(item.description).isNotEmpty ? stripHtml(item.description) : (stripHtml(item.shortDescription).isNotEmpty ? stripHtml(item.shortDescription) : 'No extra description yet.'),
                            style: const TextStyle(height: 1.45, color: HtColors.ink),
                          ),
                        if (tab == 1)
                          Column(
                            children: [
                              if (item.specs.isEmpty) const Align(alignment: Alignment.centerLeft, child: Text('No extra specifications.', style: TextStyle(color: HtColors.muted))),
                              for (final spec in item.specs)
                                Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 6),
                                  child: Row(
                                    children: [
                                      Expanded(child: Text(spec.name, style: const TextStyle(color: HtColors.muted))),
                                      Text(spec.value, style: const TextStyle(fontWeight: FontWeight.w600)),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        if (tab == 2) _reviews(context, reviews),
                        const SizedBox(height: 24),
                        Row(
                          children: [
                            IconButton.outlined(
                              onPressed: qty > 1 ? () => setState(() => qty -= 1) : null,
                              icon: const Icon(Icons.remove),
                              tooltip: 'Decrease quantity',
                            ),
                            Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Text('$qty', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700))),
                            IconButton.outlined(
                              onPressed: qty < maxQty ? () => setState(() => qty += 1) : null,
                              icon: const Icon(Icons.add),
                              tooltip: 'Increase quantity',
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: FilledButton(
                                onPressed: canBuy ? () => _addToCart(item, variant) : (callForPrice ? () => callPhone(store.phone ?? AppConfig.phone) : null),
                                child: Text(canBuy ? 'Add to cart' : (callForPrice ? 'Call for price' : 'Out of stock')),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        if (canBuy)
                          OutlinedButton(
                            onPressed: () => _addToCart(item, variant, buyNow: true),
                            child: const Text('Buy now'),
                          ),
                        if (item.related.isNotEmpty) ...[
                          const SizedBox(height: 28),
                          const Text('Related products', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
                          const SizedBox(height: 12),
                          ProductGrid(products: item.related.take(4).toList()),
                        ],
                      ],
                    ),
    );
  }

  Widget _metaRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(width: 100, child: Text(label, style: const TextStyle(color: HtColors.muted))),
          Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w600))),
        ],
      ),
    );
  }

  Widget _reviews(BuildContext context, List<ProductReview> reviews) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (reviews.isEmpty) const Text('No reviews yet. Be the first.', style: TextStyle(color: HtColors.muted)),
        for (final item in reviews) ...[
          Text('${item.name}  ${'★' * item.rating}', style: const TextStyle(fontWeight: FontWeight.w700)),
          Text(item.comment, style: const TextStyle(height: 1.4)),
          const SizedBox(height: 10),
        ],
        const SizedBox(height: 8),
        const Text('Write a review', style: TextStyle(fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        TextField(controller: reviewName, decoration: const InputDecoration(labelText: 'Your name')),
        const SizedBox(height: 8),
        Row(
          children: [
            const Text('Rating'),
            const SizedBox(width: 8),
            for (var i = 1; i <= 5; i++)
              IconButton(
                onPressed: () => setState(() => reviewRating = i),
                icon: Icon(i <= reviewRating ? Icons.star : Icons.star_border, color: HtColors.secondary),
                tooltip: '$i stars',
              ),
          ],
        ),
        TextField(controller: reviewComment, maxLines: 3, decoration: const InputDecoration(labelText: 'Comment')),
        const SizedBox(height: 10),
        FilledButton.tonal(
          onPressed: () async {
            if (reviewName.text.trim().isEmpty || reviewComment.text.trim().isEmpty) return;
            await context.read<SavedState>().addReview(
                  slug: widget.slug,
                  name: reviewName.text.trim(),
                  rating: reviewRating,
                  comment: reviewComment.text.trim(),
                );
            reviewComment.clear();
            if (mounted) setState(() {});
          },
          child: const Text('Submit review'),
        ),
      ],
    );
  }
}
