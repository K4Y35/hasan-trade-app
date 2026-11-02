import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models.dart';
import '../theme.dart';
import '../screens/shop_screen.dart';

Future<void> showOfferPopup(BuildContext context, {required OfferPopup popup, required Future<void> Function() onDismiss}) async {
  final action = await showDialog<String>(
    context: context,
    barrierDismissible: true,
    builder: (context) {
      return AlertDialog(
        title: Text(popup.title?.trim().isNotEmpty == true ? popup.title! : 'Offer'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (popup.imageUrl != null && popup.imageUrl!.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: CachedNetworkImage(imageUrl: popup.imageUrl!, fit: BoxFit.contain),
                  ),
                ),
              if (popup.body?.trim().isNotEmpty == true)
                Text(popup.body!, style: const TextStyle(height: 1.4, color: HtColors.ink)),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, 'close'), child: const Text('Close')),
          if ((popup.ctaLabel ?? '').isNotEmpty)
            FilledButton(onPressed: () => Navigator.pop(context, 'cta'), child: Text(popup.ctaLabel!)),
        ],
      );
    },
  );
  await onDismiss();
  if (action != 'cta' || !context.mounted) return;
  final url = popup.ctaUrl ?? '';
  if (url.startsWith('http')) {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  } else if (context.mounted) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ShopScreen()));
  }
}
