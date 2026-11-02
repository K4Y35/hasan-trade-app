import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models.dart';
import '../state/catalog_state.dart';
import '../theme.dart';
import 'order_detail_screen.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key, this.staff = false});
  final bool staff;

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  List<StoreOrder> orders = [];
  bool loading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final result = await context.read<CatalogState>().myOrders(staff: widget.staff);
      if (mounted) setState(() => orders = result);
    } catch (err) {
      if (mounted) setState(() => error = err.toString());
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.staff ? 'Shop orders' : 'My orders')),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : error != null
              ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(error!, textAlign: TextAlign.center)))
              : orders.isEmpty
                  ? const Center(child: Text('No orders yet', style: TextStyle(color: HtColors.muted)))
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: orders.length,
                      separatorBuilder: (context, index) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final order = orders[index];
                        return Material(
                          color: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: HtColors.line)),
                          child: ListTile(
                            title: Text(order.orderNumber, style: const TextStyle(fontWeight: FontWeight.w800)),
                            subtitle: Text('${order.status} · ${DateFormat.yMMMd().format(order.placedAt.toLocal())}'),
                            trailing: Text(formatPrice(order.total), style: const TextStyle(fontWeight: FontWeight.w700, color: HtColors.primary)),
                            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => OrderDetailScreen(id: order.id, staff: widget.staff))),
                          ),
                        );
                      },
                    ),
    );
  }
}
