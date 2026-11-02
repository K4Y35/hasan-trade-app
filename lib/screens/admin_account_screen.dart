import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/auth_state.dart';
import '../state/catalog_state.dart';
import '../theme.dart';
import '../widgets/api_error_panel.dart';
import 'profile_screen.dart';

class AdminAccountScreen extends StatelessWidget {
  const AdminAccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthState>();
    final user = auth.user;
    return Scaffold(
      appBar: AppBar(title: const Text('Admin account')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text(user?.name ?? 'Admin', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: HtColors.ink)),
          Text(user?.email ?? '', style: const TextStyle(color: HtColors.muted)),
          const SizedBox(height: 8),
          Text(
            user?.isOwner == true ? 'Superadmin · full store access' : 'Staff · orders and alerts',
            style: const TextStyle(color: HtColors.secondary, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 16),
          _tile(
            icon: Icons.manage_accounts_outlined,
            title: 'Edit profile',
            subtitle: 'Name, email and password',
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ProfileScreen())),
          ),
          const SizedBox(height: 8),
          _tile(
            icon: Icons.storefront_outlined,
            title: 'Open customer shop',
            subtitle: 'Browse the store without signing out',
            onTap: auth.viewShop,
          ),
          const SizedBox(height: 8),
          _tile(icon: Icons.logout, title: 'Sign out', onTap: auth.logout),
          const SizedBox(height: 24),
          const Text('Connection', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          const SizedBox(height: 8),
          ListTile(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: const BorderSide(color: HtColors.line)),
            tileColor: Colors.white,
            leading: const Icon(Icons.dns_outlined, color: HtColors.primary),
            title: const Text('Shop API'),
            subtitle: Text(context.watch<CatalogState>().apiUrl),
            onTap: () {
              showModalBottomSheet<void>(
                context: context,
                showDragHandle: true,
                builder: (context) => const Padding(
                  padding: EdgeInsets.fromLTRB(16, 0, 16, 32),
                  child: ApiErrorPanel(message: 'Change this if admin data cannot load.'),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _tile({required IconData icon, required String title, required VoidCallback onTap, String? subtitle}) {
    return ListTile(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: const BorderSide(color: HtColors.line)),
      tileColor: Colors.white,
      leading: Icon(icon, color: HtColors.primary),
      title: Text(title),
      subtitle: subtitle == null ? null : Text(subtitle),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}
