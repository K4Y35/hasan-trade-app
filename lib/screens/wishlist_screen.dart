import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/saved_state.dart';
import '../theme.dart';
import '../widgets/product_card.dart';
import 'shop_screen.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final items = context.watch<SavedState>().wishlist;
    return Scaffold(
      appBar: AppBar(title: const Text('Wishlist')),
      body: items.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.favorite_border, size: 48, color: HtColors.muted),
                    const SizedBox(height: 12),
                    const Text('No saved products yet', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
                    const SizedBox(height: 6),
                    const Text('Tap the heart on a product to keep it here.', textAlign: TextAlign.center, style: TextStyle(color: HtColors.muted)),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ShopScreen())),
                      child: const Text('Browse shop'),
                    ),
                  ],
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [ProductGrid(products: items)],
            ),
    );
  }
}
