import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config.dart';
import '../state/auth_state.dart';
import '../state/catalog_state.dart';
import '../theme.dart';
import '../widgets/api_error_panel.dart';
import 'about_screen.dart';
import 'compare_screen.dart';
import 'contact_screen.dart';
import 'legal_screens.dart';
import 'login_screen.dart';
import 'orders_screen.dart';
import 'profile_screen.dart';
import 'register_screen.dart';
import 'services_screen.dart';
import 'warranty_screen.dart';
import 'wishlist_screen.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  Future<void> _open(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthState>();
    final store = context.watch<CatalogState>().store;
    final phone = store.phone ?? AppConfig.phone;
    final digits = phone.replaceAll(RegExp(r'[^\d]'), '');

    return Scaffold(
      appBar: AppBar(title: const Text('Account')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          if (auth.user == null) ...[
            const Text('Welcome to Hasan Trade', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: HtColors.ink)),
            const SizedBox(height: 8),
            const Text('Sign in to track website orders, or continue as a guest at checkout.', style: TextStyle(color: HtColors.muted)),
            const SizedBox(height: 16),
            FilledButton(onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const LoginScreen())), child: const Text('Sign in')),
            const SizedBox(height: 8),
            OutlinedButton(onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const RegisterScreen())), child: const Text('Create account')),
          ] else ...[
            Text(auth.user!.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: HtColors.ink)),
            Text(auth.user!.email ?? auth.user!.kind, style: const TextStyle(color: HtColors.muted)),
            if (auth.user!.isStaff)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text('Staff account · admin panel is separate from the shop', style: TextStyle(color: HtColors.secondary, fontWeight: FontWeight.w600)),
              ),
            const SizedBox(height: 16),
            if (auth.user!.isStaff) ...[
              _tile(icon: Icons.admin_panel_settings_outlined, title: 'Open admin panel', onTap: auth.viewAdmin),
              const SizedBox(height: 8),
            ],
            _tile(
              icon: Icons.manage_accounts_outlined,
              title: 'Edit profile',
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ProfileScreen())),
            ),
            const SizedBox(height: 8),
            _tile(
              icon: Icons.receipt_long_outlined,
              title: auth.user!.isStaff ? 'Shop orders' : 'My orders',
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => OrdersScreen(staff: auth.user!.isStaff))),
            ),
            const SizedBox(height: 8),
            _tile(icon: Icons.logout, title: 'Sign out', onTap: auth.logout),
          ],
          const SizedBox(height: 24),
          const Text('Saved', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          const SizedBox(height: 8),
          _tile(
            icon: Icons.favorite_border,
            title: 'Wishlist',
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const WishlistScreen())),
          ),
          const SizedBox(height: 8),
          _tile(
            icon: Icons.compare_arrows,
            title: 'Compare',
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CompareScreen())),
          ),
          const SizedBox(height: 24),
          const Text('Hasan Trade', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          const SizedBox(height: 8),
          _tile(icon: Icons.info_outline, title: 'About us', onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AboutScreen()))),
          const SizedBox(height: 8),
          _tile(icon: Icons.handyman_outlined, title: 'Services', onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ServicesScreen()))),
          const SizedBox(height: 8),
          _tile(icon: Icons.place_outlined, title: 'Contact', onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ContactScreen()))),
          const SizedBox(height: 8),
          _tile(icon: Icons.verified_user_outlined, title: 'Warranty claim', onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const WarrantyScreen()))),
          const SizedBox(height: 8),
          _tile(icon: Icons.assignment_return_outlined, title: 'Return and exchange', onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ReturnsScreen()))),
          const SizedBox(height: 8),
          _tile(icon: Icons.gavel_outlined, title: 'Terms & payment', onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const TermsScreen()))),
          const SizedBox(height: 8),
          _tile(icon: Icons.privacy_tip_outlined, title: 'Privacy', onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PrivacyScreen()))),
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
                builder: (context) => Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                  child: ApiErrorPanel(message: 'Change this if the app cannot load products.'),
                ),
              );
            },
          ),
          const SizedBox(height: 24),
          const Text('Need help?', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          const SizedBox(height: 8),
          _tile(icon: Icons.phone_outlined, title: phone, subtitle: 'Call the showroom', color: HtColors.primary, onTap: () => _open('tel:$digits')),
          const SizedBox(height: 8),
          _tile(
            icon: Icons.support_agent_outlined,
            title: AppConfig.customerCare,
            subtitle: 'Customer care',
            color: HtColors.primary,
            onTap: () => _open('tel:${AppConfig.customerCare.replaceAll(RegExp(r'[^\d]'), '')}'),
          ),
          const SizedBox(height: 8),
          _tile(
            icon: Icons.chat_outlined,
            title: 'WhatsApp',
            subtitle: 'Message Hasan Trade',
            color: HtColors.secondary,
            onTap: () => _open('https://wa.me/${store.whatsapp?.replaceAll(RegExp(r'[^\d]'), '') ?? AppConfig.whatsapp}'),
          ),
          const SizedBox(height: 16),
          for (final social in AppConfig.social) ...[
            _tile(icon: Icons.open_in_new, title: social.$1, onTap: () => _open(social.$2)),
            const SizedBox(height: 8),
          ],
          Text(store.address ?? AppConfig.address, style: const TextStyle(color: HtColors.muted)),
        ],
      ),
    );
  }

  Widget _tile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    String? subtitle,
    Color color = HtColors.primary,
  }) {
    return ListTile(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: const BorderSide(color: HtColors.line)),
      tileColor: Colors.white,
      leading: Icon(icon, color: color),
      title: Text(title),
      subtitle: subtitle == null ? null : Text(subtitle),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}
