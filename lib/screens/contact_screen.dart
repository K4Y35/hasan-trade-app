import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config.dart';
import '../state/catalog_state.dart';
import '../theme.dart';

class ContactScreen extends StatefulWidget {
  const ContactScreen({super.key});

  @override
  State<ContactScreen> createState() => _ContactScreenState();
}

class _ContactScreenState extends State<ContactScreen> {
  final name = TextEditingController();
  final phone = TextEditingController();
  final message = TextEditingController();

  @override
  void dispose() {
    name.dispose();
    phone.dispose();
    message.dispose();
    super.dispose();
  }

  Future<void> _open(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<CatalogState>().store;
    final phoneNumber = store.phone ?? AppConfig.phone;
    final digits = phoneNumber.replaceAll(RegExp(r'[^\d+]'), '');
    final whatsapp = store.whatsapp?.replaceAll(RegExp(r'[^\d]'), '') ?? AppConfig.whatsapp;
    final emails = {
      if (store.email != null && store.email!.isNotEmpty) store.email!,
      ...AppConfig.emails,
    }.toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Contact')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          const Text('Visit the Sylhet showroom or call our specialists for installation, spare parts, and wholesale pricing.', style: TextStyle(color: HtColors.muted, height: 1.45)),
          const SizedBox(height: 16),
          Material(
            color: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: HtColors.line)),
            child: ListTile(
              leading: const Icon(Icons.place_outlined, color: HtColors.secondary),
              title: Text(store.name, style: const TextStyle(fontWeight: FontWeight.w800)),
              subtitle: Text(store.address ?? AppConfig.address),
              onTap: () => _open(AppConfig.mapsHref),
            ),
          ),
          const SizedBox(height: 10),
          ListTile(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: HtColors.line)),
            tileColor: Colors.white,
            leading: const Icon(Icons.phone_outlined, color: HtColors.primary),
            title: Text(phoneNumber),
            subtitle: const Text('Call / WhatsApp'),
            onTap: () => _open('tel:$digits'),
          ),
          const SizedBox(height: 10),
          for (final email in emails) ...[
            ListTile(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: HtColors.line)),
              tileColor: Colors.white,
              leading: const Icon(Icons.mail_outline, color: HtColors.primary),
              title: Text(email),
              onTap: () => _open('mailto:$email'),
            ),
            const SizedBox(height: 10),
          ],
          ListTile(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: HtColors.line)),
            tileColor: Colors.white,
            leading: const Icon(Icons.schedule_outlined, color: HtColors.primary),
            title: const Text('Hours'),
            subtitle: Text(store.hours ?? AppConfig.hours),
          ),
          const SizedBox(height: 20),
          const Text('Send a message', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
          const SizedBox(height: 10),
          TextField(controller: name, decoration: const InputDecoration(labelText: 'Your name / company')),
          const SizedBox(height: 10),
          TextField(controller: phone, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Phone number')),
          const SizedBox(height: 10),
          TextField(controller: message, maxLines: 4, decoration: const InputDecoration(labelText: 'How can we help?')),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () {
              final to = emails.isEmpty ? AppConfig.emails.first : emails.first;
              final subject = Uri.encodeComponent(name.text.trim().isEmpty ? 'Hasan Trade enquiry' : name.text.trim());
              final body = Uri.encodeComponent('Phone: ${phone.text.trim()}\n\n${message.text.trim()}');
              _open('mailto:$to?subject=$subject&body=$body');
            },
            child: const Text('Email us'),
          ),
          const SizedBox(height: 8),
          TextButton(onPressed: () => _open('https://wa.me/$whatsapp'), child: const Text('Or chat on WhatsApp')),
          const SizedBox(height: 16),
          FilledButton.tonal(onPressed: () => _open(AppConfig.mapsHref), child: const Text('Open in Google Maps')),
        ],
      ),
    );
  }
}
