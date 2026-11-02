import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/catalog_state.dart';
import '../theme.dart';

class ApiErrorPanel extends StatefulWidget {
  const ApiErrorPanel({super.key, required this.message});

  final String message;

  @override
  State<ApiErrorPanel> createState() => _ApiErrorPanelState();
}

class _ApiErrorPanelState extends State<ApiErrorPanel> {
  late final controller = TextEditingController(text: context.read<CatalogState>().apiUrl);

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.message, style: const TextStyle(color: HtColors.muted, height: 1.4)),
        const SizedBox(height: 8),
        const Text(
          'iPhone Simulator uses http://127.0.0.1:4000. A real iPhone needs your Mac IP, like http://192.168.0.10:4000.',
          style: TextStyle(color: HtColors.muted, fontSize: 13, height: 1.4),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: controller,
          keyboardType: TextInputType.url,
          autocorrect: false,
          decoration: const InputDecoration(labelText: 'Shop API URL'),
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: () => context.read<CatalogState>().setApiUrl(controller.text),
          child: const Text('Save & retry'),
        ),
      ],
    );
  }
}
