import 'package:flutter/material.dart';

import '../config.dart';
import '../theme.dart';
import 'warranty_screen.dart';

class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _LegalScaffold(
      title: 'Terms, billing & payment',
      paragraphs: [
        'Orders are confirmed after stock and delivery checks. Cash on delivery is available. Showroom payments may be made in cash, bKash, Nagad or Rocket. Quoted generator and transformer prices may require a site visit.',
        'Warranty follows the manufacturer’s terms. Installation and gas charging are billed separately unless stated on the invoice.',
      ],
    );
  }
}

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _LegalScaffold(
      title: 'Privacy policy',
      paragraphs: [
        'Hasan Trade Electronics collects name, phone, email and delivery address only to process orders, warranties and service requests. We do not sell customer data. Payment details for bKash, Nagad or bank transfer are handled by those providers.',
        'Contact hasantradeelectronics2014@gmail.com to review or remove your account information.',
      ],
    );
  }
}

class ReturnsScreen extends StatelessWidget {
  const ReturnsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Return and exchange')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          const Text(
            'Unused products in original packaging may be exchanged within 7 days of delivery if the seal is intact and the serial number matches the invoice. Opened refrigerators, ACs and installed electronics are covered by warranty, not return.',
            style: TextStyle(height: 1.5, fontSize: 16, color: HtColors.ink),
          ),
          const SizedBox(height: 12),
          const Text(
            'To check cover or open a claim, use the serial on the unit and the phone number given at purchase.',
            style: TextStyle(height: 1.5, fontSize: 16, color: HtColors.ink),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const WarrantyScreen())),
            child: const Text('Check warranty / file a claim'),
          ),
          const SizedBox(height: 16),
          Text(
            'Call ${AppConfig.phone} with your order number before sending any item back to the Sylhet showroom.',
            style: const TextStyle(height: 1.5, color: HtColors.muted),
          ),
        ],
      ),
    );
  }
}

class _LegalScaffold extends StatelessWidget {
  const _LegalScaffold({required this.title, required this.paragraphs});
  final String title;
  final List<String> paragraphs;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          for (final paragraph in paragraphs) ...[
            Text(paragraph, style: const TextStyle(height: 1.5, fontSize: 16, color: HtColors.ink)),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}
