import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models.dart';
import '../state/cart_state.dart';
import '../state/saved_state.dart';
import '../theme.dart';
import '../screens/product_screen.dart';

class ProductCard extends StatelessWidget {
  const ProductCard({super.key, required this.product, this.onTap, this.onAdd});

  final Product product;
  final VoidCallback? onTap;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    final variant = product.variant;
    final price = variant?.price ?? 0;
    final compare = variant?.compareAtPrice;
    final onSale = compare != null && compare > price && price > 0;
    final image = product.images.isEmpty ? null : product.images.first;
    final saved = context.watch<SavedState>().isWishlisted(product.id);

    return Material(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: HtColors.line),
      ),
      child: InkWell(
        onTap: onTap ?? () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ProductScreen(slug: product.slug))),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  children: [
                    Center(
                      child: image == null
                          ? const Icon(Icons.image_outlined, color: HtColors.muted, size: 40)
                          : CachedNetworkImage(imageUrl: image, fit: BoxFit.contain),
                    ),
                    Positioned(
                      left: 0,
                      top: 0,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (onSale)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(color: HtColors.secondary, borderRadius: BorderRadius.circular(20)),
                              child: Text(
                                '-${(((compare - price) / compare) * 100).round()}%',
                                style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700),
                              ),
                            ),
                          if (!product.inStock || price <= 0) ...[
                            if (onSale) const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(color: HtColors.ink.withValues(alpha: 0.82), borderRadius: BorderRadius.circular(20)),
                              child: const Text('Out of stock', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
                            ),
                          ],
                        ],
                      ),
                    ),
                    Positioned(
                      right: 0,
                      top: 0,
                      child: IconButton(
                        tooltip: saved ? 'Remove from wishlist' : 'Add to wishlist',
                        onPressed: () => context.read<SavedState>().toggleWishlist(product),
                        icon: Icon(saved ? Icons.favorite : Icons.favorite_border, color: saved ? HtColors.secondary : HtColors.muted, size: 20),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              if (product.brandName != null)
                Text(product.brandName!.toUpperCase(), style: const TextStyle(color: HtColors.muted, fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.8)),
              Text(product.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: HtColors.ink, fontWeight: FontWeight.w700, height: 1.25)),
              const Spacer(),
              Row(
                children: [
                  Expanded(
                    child: Text(price > 0 ? formatPrice(price) : 'Call for price', style: const TextStyle(color: HtColors.primary, fontWeight: FontWeight.w800, fontSize: 13)),
                  ),
                  IconButton.filled(
                    onPressed: product.canBuy
                        ? (onAdd ??
                            () async {
                              await context.read<CartState>().add(product);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${product.name} added to cart')));
                              }
                            })
                        : null,
                    icon: Icon(product.hasPrice ? Icons.add_shopping_cart_outlined : Icons.phone_outlined, size: 18),
                    style: IconButton.styleFrom(
                      backgroundColor: HtColors.primary,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(40, 40),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    tooltip: 'Add ${product.name} to cart',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ProductListTile extends StatelessWidget {
  const ProductListTile({super.key, required this.product});
  final Product product;

  @override
  Widget build(BuildContext context) {
    final variant = product.variant;
    final price = variant?.price ?? 0;
    final compare = variant?.compareAtPrice;
    final image = product.images.isEmpty ? null : product.images.first;
    final inStock = product.inStock && price > 0;

    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: HtColors.line)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ProductScreen(slug: product.slug))),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              SizedBox(
                width: 76,
                height: 76,
                child: image == null
                    ? const Icon(Icons.image_outlined, color: HtColors.muted)
                    : CachedNetworkImage(imageUrl: image, fit: BoxFit.contain),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (product.brandName != null)
                      Text(product.brandName!.toUpperCase(), style: const TextStyle(color: HtColors.muted, fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.8)),
                    Text(product.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, height: 1.25)),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(price > 0 ? formatPrice(price) : 'Call for price', style: const TextStyle(color: HtColors.primary, fontWeight: FontWeight.w800)),
                        if (compare != null && compare > price) ...[
                          const SizedBox(width: 6),
                          Text(formatPrice(compare), style: const TextStyle(decoration: TextDecoration.lineThrough, color: HtColors.muted, fontSize: 12)),
                        ],
                      ],
                    ),
                    Text(inStock ? (price > 0 ? 'In stock' : 'Call for price') : 'Out of stock', style: TextStyle(fontSize: 12, color: inStock && price > 0 ? const Color(0xFF047857) : HtColors.muted, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              IconButton.filled(
                onPressed: product.canBuy
                    ? () async {
                        await context.read<CartState>().add(product);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${product.name} added to cart')));
                        }
                      }
                    : null,
                icon: const Icon(Icons.add_shopping_cart_outlined, size: 18),
                style: IconButton.styleFrom(backgroundColor: HtColors.primary, foregroundColor: Colors.white),
                tooltip: 'Add ${product.name} to cart',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ProductGrid extends StatelessWidget {
  const ProductGrid({super.key, required this.products, this.shrinkWrap = true});

  final List<Product> products;
  final bool shrinkWrap;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      itemCount: products.length,
      shrinkWrap: shrinkWrap,
      physics: shrinkWrap ? const NeverScrollableScrollPhysics() : null,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.62,
      ),
      itemBuilder: (context, index) => ProductCard(product: products[index]),
    );
  }
}
