import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models.dart';
import '../state/cart_state.dart';
import '../theme.dart';
import 'checkout_screen.dart';
import 'product_screen.dart';
import 'shop_screen.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartState>();
    return Scaffold(
      appBar: AppBar(title: const Text('Cart')),
      body: cart.items.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Your cart is empty', style: TextStyle(color: HtColors.muted, fontSize: 16)),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ShopScreen())),
                      child: const Text('Browse shop'),
                    ),
                  ],
                ),
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: cart.items.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final item = cart.items[index];
                      return Material(
                        color: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: HtColors.line)),
                        child: ListTile(
                          onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ProductScreen(slug: item.slug))),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          leading: SizedBox(
                            width: 56,
                            height: 56,
                            child: item.imageUrl == null
                                ? const Icon(Icons.image_outlined)
                                : CachedNetworkImage(imageUrl: item.imageUrl!, fit: BoxFit.contain),
                          ),
                          title: Text(item.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
                          subtitle: Text(formatPrice(item.lineTotal)),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                tooltip: 'Decrease ${item.name}',
                                onPressed: () => cart.setQty(item.variantId, item.quantity - 1),
                                icon: const Icon(Icons.remove_circle_outline),
                              ),
                              Text('${item.quantity}', style: const TextStyle(fontWeight: FontWeight.w700)),
                              IconButton(
                                tooltip: 'Increase ${item.name}',
                                onPressed: () => cart.setQty(item.variantId, item.quantity + 1),
                                icon: const Icon(Icons.add_circle_outline),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Material(
                  color: Colors.white,
                  elevation: 8,
                  child: SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              const Text('Subtotal', style: TextStyle(color: HtColors.muted)),
                              const Spacer(),
                              Text(formatPrice(cart.subtotal), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: HtColors.primary)),
                            ],
                          ),
                          const SizedBox(height: 10),
                          FilledButton(
                            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CheckoutScreen())),
                            child: const Text('Checkout · Cash on delivery'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
