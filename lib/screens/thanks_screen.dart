import 'package:flutter/material.dart';

import '../theme.dart';
import 'order_detail_screen.dart';
import 'shop_screen.dart';

class ThanksScreen extends StatelessWidget {
  const ThanksScreen({super.key, required this.orderNumber, this.orderId, this.staff = false});

  final String orderNumber;
  final String? orderId;
  final bool staff;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Order placed')),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(24, 32, 24, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.check_circle, color: Color(0xFF047857), size: 56),
            const SizedBox(height: 16),
            const Text('Thank you', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: HtColors.ink)),
            const SizedBox(height: 8),
            Text(
              'Your order $orderNumber is confirmed. Pay cash on delivery when it arrives.',
              style: const TextStyle(height: 1.45, fontSize: 16, color: HtColors.muted),
            ),
            const Spacer(),
            if (orderId != null)
              FilledButton(
                onPressed: () => Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => OrderDetailScreen(id: orderId!, staff: staff))),
                child: const Text('View order'),
              ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () {
                Navigator.of(context).popUntil((route) => route.isFirst);
              },
              child: const Text('Back to shop'),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ShopScreen())),
              child: const Text('Keep shopping'),
            ),
          ],
        ),
      ),
    );
  }
}
