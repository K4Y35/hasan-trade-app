import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config.dart';
import '../models.dart';
import '../state/catalog_state.dart';
import '../theme.dart';
import 'contact_screen.dart';
import 'shop_screen.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<CatalogState>().store;
    final paragraphs = stripHtml(store.description).isNotEmpty ? [stripHtml(store.description)] : AppConfig.about;

    return Scaffold(
      appBar: AppBar(title: const Text('About us')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text(store.name, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: HtColors.ink)),
          const SizedBox(height: 16),
          for (final paragraph in paragraphs) ...[
            Text(paragraph, style: const TextStyle(height: 1.5, fontSize: 16, color: HtColors.ink)),
            const SizedBox(height: 12),
          ],
          const SizedBox(height: 8),
          _infoCard('Showroom', store.address ?? AppConfig.address),
          const SizedBox(height: 10),
          _infoCard('Hours', store.hours ?? AppConfig.hours),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ShopScreen())),
            child: const Text('Shop products'),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ContactScreen())),
            child: const Text('Contact'),
          ),
        ],
      ),
    );
  }

  Widget _infoCard(String label, String value) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: HtColors.line)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label.toUpperCase(), style: const TextStyle(color: HtColors.muted, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1)),
          const SizedBox(height: 6),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600, height: 1.4)),
        ],
      ),
    );
  }
}
