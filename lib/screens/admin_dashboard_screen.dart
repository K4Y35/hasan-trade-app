import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models.dart';
import '../state/admin_state.dart';
import '../state/auth_state.dart';
import '../theme.dart';
import 'order_detail_screen.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final admin = context.watch<AdminState>();
    final auth = context.watch<AuthState>();
    final overview = admin.overview;

    return Scaffold(
      appBar: AppBar(
        title: Text(auth.user?.isOwner == true ? 'Superadmin' : 'Admin'),
        actions: [
          TextButton(
            onPressed: auth.viewShop,
            child: const Text('View shop'),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await admin.loadOverview();
          await admin.refreshAlerts(notify: true);
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            Text(
              'Hello ${auth.user?.name ?? 'Admin'}',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: HtColors.ink),
            ),
            const SizedBox(height: 4),
            const Text(
              'Website and app orders land here. Regular customers still see the shop.',
              style: TextStyle(color: HtColors.muted),
            ),
            const SizedBox(height: 16),
            if (admin.loadingOverview && overview == null)
              const Padding(
                padding: EdgeInsets.only(top: 48),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (admin.error != null && overview == null)
              Padding(
                padding: const EdgeInsets.only(top: 24),
                child: Text(admin.error!, style: const TextStyle(color: Color(0xFFDC2626))),
              )
            else if (overview != null) ...[
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  _stat('Open orders', '${overview.pendingOrders}', Icons.pending_actions_outlined, HtColors.secondary),
                  _stat('All orders', '${overview.orders}', Icons.receipt_long_outlined, HtColors.primary),
                  _stat('Web sales', formatPrice(overview.webRevenue), Icons.language, HtColors.accent),
                  _stat('POS sales', formatPrice(overview.posRevenue), Icons.point_of_sale_outlined, HtColors.ink),
                  _stat('Products', '${overview.products}', Icons.inventory_2_outlined, HtColors.primary),
                  _stat('Low stock', '${overview.lowStock}', Icons.warning_amber_outlined, HtColors.secondary),
                ],
              ),
              const SizedBox(height: 24),
              const Text('Latest orders', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
              const SizedBox(height: 8),
              if (overview.recentOrders.isEmpty)
                const Text('No orders yet', style: TextStyle(color: HtColors.muted))
              else
                for (final order in overview.recentOrders) ...[
                  _orderTile(context, order),
                  const SizedBox(height: 8),
                ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _stat(String label, String value, IconData icon, Color color) {
    return SizedBox(
      width: 168,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: HtColors.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 10),
            Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: HtColors.ink)),
            const SizedBox(height: 2),
            Text(label, style: const TextStyle(color: HtColors.muted, fontSize: 13)),
          ],
        ),
      ),
    );
  }

  Widget _orderTile(BuildContext context, StoreOrder order) {
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: HtColors.line)),
      child: ListTile(
        title: Text(order.orderNumber, style: const TextStyle(fontWeight: FontWeight.w800)),
        subtitle: Text('${order.status} · ${order.name ?? 'Customer'} · ${DateFormat.MMMd().format(order.placedAt.toLocal())}'),
        trailing: Text(formatPrice(order.total), style: const TextStyle(fontWeight: FontWeight.w700, color: HtColors.primary)),
        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => OrderDetailScreen(id: order.id, staff: true))),
      ),
    );
  }
}
