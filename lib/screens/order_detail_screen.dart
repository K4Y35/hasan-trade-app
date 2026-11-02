import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models.dart';
import '../state/auth_state.dart';
import '../state/catalog_state.dart';
import '../theme.dart';

class OrderDetailScreen extends StatefulWidget {
  const OrderDetailScreen({super.key, required this.id, this.staff = false});
  final String id;
  final bool staff;

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

const _statuses = ['PENDING', 'CONFIRMED', 'PROCESSING', 'SHIPPED', 'DELIVERED', 'CANCELLED', 'REFUNDED'];

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  StoreOrder? order;
  String? error;
  bool loading = true;
  bool updating = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final result = await context.read<CatalogState>().order(widget.id, staff: widget.staff);
      if (mounted) setState(() => order = result);
    } catch (err) {
      if (mounted) setState(() => error = err.toString());
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> _setStatus(String status) async {
    setState(() {
      updating = true;
      error = null;
    });
    try {
      final result = await context.read<CatalogState>().setOrderStatus(widget.id, status);
      if (mounted) setState(() => order = result);
    } catch (err) {
      if (mounted) setState(() => error = err.toString());
    } finally {
      if (mounted) setState(() => updating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final item = order;
    final canWrite = widget.staff && context.watch<AuthState>().user?.canWriteOrders == true;
    return Scaffold(
      appBar: AppBar(title: Text(item?.orderNumber ?? 'Order')),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : error != null && item == null
              ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(error!, textAlign: TextAlign.center)))
              : item == null
                  ? const SizedBox.shrink()
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                      children: [
                        if (error != null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Text(error!, style: const TextStyle(color: Color(0xFFDC2626))),
                          ),
                        Text(item.status, style: const TextStyle(color: HtColors.secondary, fontWeight: FontWeight.w700)),
                        Text(DateFormat.yMMMd().add_jm().format(item.placedAt.toLocal()), style: const TextStyle(color: HtColors.muted)),
                        if (canWrite) ...[
                          const SizedBox(height: 12),
                          const Text('Update status', style: TextStyle(fontWeight: FontWeight.w700)),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final status in _statuses)
                                ChoiceChip(
                                  label: Text(status),
                                  selected: item.status == status,
                                  onSelected: updating || item.status == status ? null : (_) => _setStatus(status),
                                ),
                            ],
                          ),
                        ],
                        const SizedBox(height: 16),
                        for (final line in item.items)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Row(
                              children: [
                                Expanded(child: Text('${line.name} × ${line.quantity}', style: const TextStyle(fontWeight: FontWeight.w600))),
                                Text(formatPrice(line.total)),
                              ],
                            ),
                          ),
                        const Divider(),
                        _row('Subtotal', formatPrice(item.subtotal)),
                        if (item.discount > 0) _row('Discount', '−${formatPrice(item.discount)}'),
                        if (item.couponCode != null) _row('Coupon', item.couponCode!),
                        _row('Total', formatPrice(item.total), bold: true),
                        const SizedBox(height: 16),
                        if (item.name != null) _row('Name', item.name!),
                        if (item.phone != null) _row('Phone', item.phone!),
                        if (item.email != null) _row('Email', item.email!),
                        if (item.address != null)
                          _row(
                            'Address',
                            [
                              item.address!['line1'],
                              item.address!['district'],
                              item.address!['division'],
                            ].whereType<String>().where((value) => value.isNotEmpty).join(', '),
                          ),
                        if (item.notes != null && item.notes!.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          const Text('Notes', style: TextStyle(color: HtColors.muted, fontWeight: FontWeight.w600)),
                          Text(item.notes!),
                        ],
                        const SizedBox(height: 16),
                        const Text('Cash on delivery', style: TextStyle(fontWeight: FontWeight.w700)),
                      ],
                    ),
    );
  }

  Widget _row(String label, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: TextStyle(color: HtColors.muted, fontWeight: bold ? FontWeight.w700 : FontWeight.w500))),
          Text(value, style: TextStyle(fontWeight: bold ? FontWeight.w800 : FontWeight.w600, color: bold ? HtColors.primary : HtColors.ink)),
        ],
      ),
    );
  }
}
