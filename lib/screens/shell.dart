import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/auth_state.dart';
import '../state/cart_state.dart';
import '../state/catalog_state.dart';
import '../theme.dart';
import '../widgets/offer_popup.dart';
import 'account_screen.dart';
import 'cart_screen.dart';
import 'home_screen.dart';
import 'shop_screen.dart';

class ShopShell extends StatefulWidget {
  const ShopShell({super.key});

  @override
  State<ShopShell> createState() => _ShopShellState();
}

class _ShopShellState extends State<ShopShell> {
  int index = 0;
  bool offerChecked = false;
  CatalogState? catalog;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeOffer());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    catalog ??= context.read<CatalogState>();
  }

  Future<void> _maybeOffer() async {
    if (offerChecked || !mounted) return;
    final catalog = context.read<CatalogState>();
    if (catalog.loading) {
      catalog.addListener(_onCatalog);
      return;
    }
    await _showIfNeeded(catalog);
  }

  void _onCatalog() {
    final catalog = context.read<CatalogState>();
    if (catalog.loading) return;
    catalog.removeListener(_onCatalog);
    _showIfNeeded(catalog);
  }

  Future<void> _showIfNeeded(CatalogState catalog) async {
    if (offerChecked || !mounted) return;
    offerChecked = true;
    final popup = catalog.store.popup;
    if (popup == null) return;
    final show = await catalog.shouldShowOffer();
    if (!show || !mounted) return;
    await showOfferPopup(context, popup: popup, onDismiss: catalog.dismissOffer);
  }

  @override
  void dispose() {
    catalog?.removeListener(_onCatalog);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cartCount = context.watch<CartState>().count;
    final auth = context.watch<AuthState>();
    final pages = [
      const HomeScreen(),
      const ShopScreen(),
      const CartScreen(),
      const AccountScreen(),
    ];

    return Scaffold(
      body: Column(
        children: [
          if (auth.isAdmin)
            Material(
              color: HtColors.ink,
              child: SafeArea(
                bottom: false,
                child: ListTile(
                  dense: true,
                  title: const Text('Admin shop view', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                  subtitle: const Text('Customers still see the regular store', style: TextStyle(color: Colors.white70, fontSize: 12)),
                  trailing: TextButton(onPressed: auth.viewAdmin, child: const Text('Admin panel')),
                ),
              ),
            ),
          Expanded(child: IndexedStack(index: index, children: pages)),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (value) => setState(() => index = value),
        destinations: [
          const NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
          const NavigationDestination(icon: Icon(Icons.storefront_outlined), selectedIcon: Icon(Icons.storefront), label: 'Shop'),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: cartCount > 0,
              backgroundColor: HtColors.secondary,
              label: Text('$cartCount'),
              child: const Icon(Icons.shopping_bag_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: cartCount > 0,
              backgroundColor: HtColors.secondary,
              label: Text('$cartCount'),
              child: const Icon(Icons.shopping_bag),
            ),
            label: 'Cart',
          ),
          const NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Account'),
        ],
      ),
    );
  }
}
