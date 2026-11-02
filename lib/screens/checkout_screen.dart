import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models.dart';
import '../state/auth_state.dart';
import '../state/cart_state.dart';
import '../state/catalog_state.dart';
import '../theme.dart';
import 'thanks_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final formKey = GlobalKey<FormState>();
  final name = TextEditingController();
  final phone = TextEditingController();
  final email = TextEditingController();
  final line1 = TextEditingController();
  final district = TextEditingController(text: 'Sylhet');
  final division = TextEditingController(text: 'Sylhet');
  final notes = TextEditingController();
  final couponCode = TextEditingController();
  String? error;
  String? couponError;
  bool submitting = false;
  bool applying = false;
  Map<String, dynamic>? coupon;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthState>().user;
    if (user != null) {
      name.text = user.name;
      email.text = user.email ?? '';
      phone.text = user.phone ?? '';
    }
  }

  @override
  void dispose() {
    name.dispose();
    phone.dispose();
    email.dispose();
    line1.dispose();
    district.dispose();
    division.dispose();
    notes.dispose();
    couponCode.dispose();
    super.dispose();
  }

  Future<void> _applyCoupon() async {
    setState(() {
      applying = true;
      couponError = null;
    });
    try {
      final cart = context.read<CartState>();
      final result = await context.read<CatalogState>().previewCoupon(couponCode.text.trim(), cart.items);
      setState(() => coupon = result);
    } catch (err) {
      setState(() {
        coupon = null;
        couponError = err.toString();
      });
    } finally {
      if (mounted) setState(() => applying = false);
    }
  }

  Future<void> _placeOrder() async {
    if (!formKey.currentState!.validate()) return;
    final cart = context.read<CartState>();
    setState(() {
      submitting = true;
      error = null;
    });
    try {
      final order = await context.read<CatalogState>().checkout({
        'name': name.text.trim(),
        'phone': phone.text.trim(),
        'email': email.text.trim().isEmpty ? null : email.text.trim(),
        'notes': notes.text.trim().isEmpty ? null : notes.text.trim(),
        'payment': 'COD',
        if (coupon?['code'] != null) 'couponCode': coupon!['code'],
        'shippingAddress': {
          'name': name.text.trim(),
          'phone': phone.text.trim(),
          'line1': line1.text.trim(),
          'district': district.text.trim(),
          'division': division.text.trim(),
        },
        'items': [
          for (final item in cart.items) {'variantId': item.variantId, 'quantity': item.quantity},
        ],
      });
      await cart.clear();
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => ThanksScreen(
            orderNumber: '${order['orderNumber'] ?? ''}',
            orderId: order['id'] as String?,
            staff: context.read<AuthState>().user?.isStaff ?? false,
          ),
        ),
      );
    } catch (err) {
      setState(() => error = err.toString());
    } finally {
      if (mounted) setState(() => submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartState>();
    final discount = (coupon?['discount'] as num?)?.toDouble() ?? 0;
    final total = (cart.subtotal - discount).clamp(0, double.infinity);

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            const Text('Cash on delivery', style: TextStyle(color: HtColors.secondary, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            const Text('Pay when the order arrives. Use a phone number the delivery team can reach.', style: TextStyle(color: HtColors.muted)),
            const SizedBox(height: 8),
            const Text(
              'bKash, Nagad and Rocket are accepted at the Sylhet showroom. This app checkout is cash on delivery only.',
              style: TextStyle(color: HtColors.muted, height: 1.4),
            ),
            const SizedBox(height: 16),
            const Text('Your order', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
            const SizedBox(height: 8),
            for (final item in cart.items)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Expanded(child: Text('${item.name} × ${item.quantity}', style: const TextStyle(fontWeight: FontWeight.w600))),
                    Text(formatPrice(item.lineTotal)),
                  ],
                ),
              ),
            const SizedBox(height: 12),
            TextFormField(
              controller: name,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Full name'),
              validator: (value) => (value == null || value.trim().isEmpty) ? 'Enter your name' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Phone'),
              validator: (value) => (value == null || value.trim().length < 8) ? 'Enter a valid phone number' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: email,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Email (optional)'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: line1,
              decoration: const InputDecoration(labelText: 'Address'),
              validator: (value) => (value == null || value.trim().isEmpty) ? 'Enter your address' : null,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: district,
                    decoration: const InputDecoration(labelText: 'District'),
                    validator: (value) => (value == null || value.trim().isEmpty) ? 'Required' : null,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: division,
                    decoration: const InputDecoration(labelText: 'Division'),
                    validator: (value) => (value == null || value.trim().isEmpty) ? 'Required' : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: notes,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Notes (optional)'),
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: TextField(controller: couponCode, decoration: InputDecoration(labelText: 'Coupon', errorText: couponError))),
                const SizedBox(width: 8),
                FilledButton.tonal(onPressed: applying ? null : _applyCoupon, child: applying ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Apply')),
              ],
            ),
            const SizedBox(height: 20),
            Text('Subtotal ${formatPrice(cart.subtotal)}', style: const TextStyle(fontWeight: FontWeight.w600)),
            if (discount > 0) Text('Discount −${formatPrice(discount)}', style: const TextStyle(color: Color(0xFF047857))),
            Text('Total ${formatPrice(total.toDouble())}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: HtColors.primary)),
            if (error != null) ...[
              const SizedBox(height: 12),
              Text(error!, style: const TextStyle(color: Color(0xFFDC2626))),
            ],
            const SizedBox(height: 16),
            FilledButton(onPressed: submitting ? null : _placeOrder, child: Text(submitting ? 'Placing order…' : 'Place order')),
          ],
        ),
      ),
    );
  }
}
