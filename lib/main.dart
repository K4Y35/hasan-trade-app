import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'api/client.dart';
import 'screens/admin_shell.dart';
import 'screens/shell.dart';
import 'state/admin_state.dart';
import 'state/auth_state.dart';
import 'state/cart_state.dart';
import 'state/catalog_state.dart';
import 'state/saved_state.dart';
import 'theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const HasanTradeApp());
}

class HasanTradeApp extends StatefulWidget {
  const HasanTradeApp({super.key});

  @override
  State<HasanTradeApp> createState() => _HasanTradeAppState();
}

class _HasanTradeAppState extends State<HasanTradeApp> {
  final api = ApiClient();
  late final auth = AuthState(api);
  late final cart = CartState();
  late final catalog = CatalogState(api);
  late final saved = SavedState(api);
  late final admin = AdminState(api, auth);
  String? syncedUserId;

  @override
  void initState() {
    super.initState();
    auth.addListener(_syncWishlist);
    _boot();
  }

  @override
  void dispose() {
    auth.removeListener(_syncWishlist);
    super.dispose();
  }

  void _syncWishlist() {
    final id = auth.user?.id;
    if (id == null) {
      syncedUserId = null;
      return;
    }
    if (syncedUserId == id) return;
    syncedUserId = id;
    saved.syncWithAccount();
  }

  Future<void> _boot() async {
    await catalog.restoreApiUrl();
    await Future.wait([auth.restore(), cart.restore(), saved.restore(), catalog.load()]);
    _syncWishlist();
    if (auth.isAdmin) await admin.start();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: auth),
        ChangeNotifierProvider.value(value: cart),
        ChangeNotifierProvider.value(value: saved),
        ChangeNotifierProvider.value(value: catalog),
        ChangeNotifierProvider.value(value: admin),
      ],
      child: const AppRoot(),
    );
  }
}

class AppRoot extends StatelessWidget {
  const AppRoot({super.key});

  @override
  Widget build(BuildContext context) {
    final adminView = context.select<AuthState, bool>((auth) => auth.isAdminView);
    return MaterialApp(
      key: ValueKey(adminView ? 'admin' : 'shop'),
      title: 'Hasan Trade',
      debugShowCheckedModeBanner: false,
      theme: hasanTradeTheme(),
      home: adminView ? const AdminShell() : const ShopShell(),
    );
  }
}
