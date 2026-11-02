import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../state/admin_state.dart';
import '../theme.dart';
import 'order_detail_screen.dart';

class AdminAlertsScreen extends StatelessWidget {
  const AdminAlertsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final admin = context.watch<AdminState>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Order alerts'),
        actions: [
          if (admin.unreadCount > 0)
            TextButton(onPressed: admin.markAllRead, child: const Text('Mark all read')),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => admin.refreshAlerts(notify: true),
        child: admin.alerts.isEmpty
            ? ListView(
                children: const [
                  SizedBox(height: 80),
                  Center(child: Text('No order alerts yet', style: TextStyle(color: HtColors.muted))),
                ],
              )
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                itemCount: admin.alerts.length,
                separatorBuilder: (context, index) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final alert = admin.alerts[index];
                  return Material(
                    color: alert.unread ? const Color(0xFFEFF6FF) : Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: HtColors.line)),
                    child: ListTile(
                      title: Text(alert.title, style: TextStyle(fontWeight: alert.unread ? FontWeight.w800 : FontWeight.w600)),
                      subtitle: Text('${alert.body}\n${DateFormat.MMMd().add_jm().format(alert.createdAt.toLocal())}'),
                      isThreeLine: true,
                      trailing: alert.unread ? const Icon(Icons.circle, size: 10, color: HtColors.secondary) : null,
                      onTap: () async {
                        if (alert.unread) await admin.markRead(alert.id);
                        final orderId = alert.orderId;
                        if (orderId == null || !context.mounted) return;
                        await Navigator.of(context).push(MaterialPageRoute(builder: (_) => OrderDetailScreen(id: orderId, staff: true)));
                      },
                    ),
                  );
                },
              ),
      ),
    );
  }
}
