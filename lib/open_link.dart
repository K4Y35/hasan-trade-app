import 'package:url_launcher/url_launcher.dart';

import 'config.dart';

Future<void> openLink(String url) async {
  final uri = Uri.parse(url);
  if (await canLaunchUrl(uri)) {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}

String digitsOf(String value) => value.replaceAll(RegExp(r'[^\d+]'), '');

Future<void> callPhone(String phone) => openLink('tel:${digitsOf(phone)}');

Future<void> openWhatsApp([String? number]) {
  final digits = (number ?? AppConfig.whatsapp).replaceAll(RegExp(r'[^\d]'), '');
  return openLink('https://wa.me/$digits');
}
