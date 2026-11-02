import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models.dart';
import '../state/admin_state.dart';
import '../theme.dart';
import 'order_detail_screen.dart';

class AdminOrdersScreen extends StatelessWidget {
  const AdminOrdersScreen({super.key});

  static const filters = [
    ('All', ''),
    ('Pending', 'PENDING'),
    ('Confirmed', 'CONFIRMED'),
    ('Processing', 'PROCESSING'),
    ('Shipped', 'SHIPPED'),
    ('Delivered', 'DELIVERED'),
    ('Cancelled', 'CANCELLED'),
  ];

  @override
  Widget build(BuildContext context) {
    final admin = context.watch<AdminState>();
    return Scaffold(
      appBar: AppBar(title: const Text('Shop orders')),
      body: Column(
        children: [
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                for (final filter in filters)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(filter.$1),
                      selected: (admin.orderStatus ?? '') == filter.$2,
                      onSelected: (_) => admin.loadOrders(status: filter.$2),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: admin.loadOrders,
              child: admin.loadingOrders && admin.orders.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : admin.orders.isEmpty
                      ? ListView(
                          children: const [
                            SizedBox(height: 80),
                            Center(child: Text('No orders in this filter', style: TextStyle(color: HtColors.muted))),
                          ],
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                          itemCount: admin.orders.length,
                          separatorBuilder: (context, index) => const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final order = admin.orders[index];
                            return Material(
                              color: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: HtColors.line)),
                              child: ListTile(
                                title: Text(order.orderNumber, style: const TextStyle(fontWeight: FontWeight.w800)),
                                subtitle: Text(
                                  '${order.status} · ${order.name ?? 'Customer'}\n${DateFormat.yMMMd().add_jm().format(order.placedAt.toLocal())}',
                                ),
                                isThreeLine: true,
                                trailing: Text(formatPrice(order.total), style: const TextStyle(fontWeight: FontWeight.w700, color: HtColors.primary)),
                                onTap: () async {
                                  await Navigator.of(context).push(MaterialPageRoute(builder: (_) => OrderDetailScreen(id: order.id, staff: true)));
                                  if (context.mounted) admin.loadOrders();
                                },
                              ),
                            );
                          },
                        ),
            ),
          ),
        ],
      ),
    );
  }
}
