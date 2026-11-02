import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config.dart';
import '../state/catalog_state.dart';
import '../theme.dart';
import 'shop_screen.dart';

class ServicesScreen extends StatelessWidget {
  const ServicesScreen({super.key});

  static const services = [
    ('AC installation', 'Split, cassette, ceiling and floor-standing installation with copper pipe, insulation and drainage done to manufacturer spec.'),
    ('AC servicing', 'Gas charging, jet wash, indoor/outdoor cleaning, PCB and compressor diagnosis for Gree, Haier, Midea, General and Safe units.'),
    ('Spare parts', 'Manifold gauges, copper pipe, capacitors, contactors, refrigerant and genuine-quality HVAC tools from the showroom.'),
    ('CCTV & generators', 'Camera, DVR and generator commissioning for homes, shops and industrial sites across Sylhet.'),
  ];

  Future<void> _open(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<CatalogState>().store;
    final phone = store.phone ?? AppConfig.phone;
    final digits = phone.replaceAll(RegExp(r'[^\d+]'), '');
    final whatsapp = store.whatsapp?.replaceAll(RegExp(r'[^\d]'), '') ?? AppConfig.whatsapp;

    return Scaffold(
      appBar: AppBar(title: const Text('Services')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          const Text('AC servicing & installation', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: HtColors.ink)),
          const SizedBox(height: 8),
          Text(
            'Book installation or after-sales service from the ${store.name} team. Call $phone or WhatsApp for a same-day estimate.',
            style: const TextStyle(color: HtColors.muted, height: 1.45),
          ),
          const SizedBox(height: 16),
          for (final item in services) ...[
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: HtColors.line)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.$1, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
                  const SizedBox(height: 6),
                  Text(item.$2, style: const TextStyle(color: HtColors.ink, height: 1.4)),
                ],
              ),
            ),
          ],
          FilledButton(onPressed: () => _open('tel:$digits'), child: Text('Call $phone')),
          const SizedBox(height: 8),
          FilledButton.tonal(onPressed: () => _open('https://wa.me/$whatsapp'), child: const Text('WhatsApp')),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ShopScreen(categorySlug: 'ac-spare-parts', title: 'Spare parts'))),
            child: const Text('Browse spare parts'),
          ),
        ],
      ),
    );
  }
}
