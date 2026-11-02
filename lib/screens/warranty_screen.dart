import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models.dart';
import '../state/catalog_state.dart';
import '../theme.dart';
import 'legal_screens.dart';

class WarrantyScreen extends StatefulWidget {
  const WarrantyScreen({super.key});

  @override
  State<WarrantyScreen> createState() => _WarrantyScreenState();
}

class _WarrantyScreenState extends State<WarrantyScreen> {
  final serial = TextEditingController();
  final phone = TextEditingController();
  final description = TextEditingController();
  WarrantyCoverage? coverage;
  String? error;
  bool looking = false;
  bool sending = false;
  bool submitted = false;

  @override
  void dispose() {
    serial.dispose();
    phone.dispose();
    description.dispose();
    super.dispose();
  }

  String _statusCopy(String status) {
    return switch (status) {
      'ACTIVE' => 'In cover',
      'CLAIMED' => 'A claim is in progress',
      'EXPIRED' => 'Cover has ended',
      'VOID' => 'No longer valid',
      'OPEN' => 'Received — the shop will call you',
      'IN_PROGRESS' => 'Being looked at',
      'RESOLVED' => 'Resolved',
      'REJECTED' => 'Declined',
      _ => status,
    };
  }

  Future<void> _lookup() async {
    setState(() {
      looking = true;
      error = null;
      coverage = null;
      submitted = false;
    });
    try {
      final result = await context.read<CatalogState>().lookupWarranty(serial: serial.text, phone: phone.text);
      if (mounted) setState(() => coverage = result);
    } catch (err) {
      if (mounted) setState(() => error = err.toString());
    } finally {
      if (mounted) setState(() => looking = false);
    }
  }

  Future<void> _claim() async {
    if (description.text.trim().length < 10) {
      setState(() => error = 'Please describe the fault in a little more detail.');
      return;
    }
    setState(() {
      sending = true;
      error = null;
    });
    try {
      await context.read<CatalogState>().claimWarranty(serial: serial.text, phone: phone.text, description: description.text);
      if (mounted) setState(() => submitted = true);
    } catch (err) {
      if (mounted) setState(() => error = err.toString());
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final item = coverage;
    return Scaffold(
      appBar: AppBar(title: const Text('Warranty claim')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          const Text(
            'Enter the serial on the unit and the phone number given at purchase. If cover is still valid you can describe the fault here — the Sylhet showroom will call you.',
            style: TextStyle(color: HtColors.muted, height: 1.45),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: serial,
            textCapitalization: TextCapitalization.characters,
            decoration: const InputDecoration(labelText: 'Serial number', hintText: 'Printed on the rating plate'),
            onChanged: (_) => setState(() {
              coverage = null;
              submitted = false;
            }),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: phone,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(labelText: 'Phone used at purchase'),
            onChanged: (_) => setState(() {
              coverage = null;
              submitted = false;
            }),
          ),
          if (error != null && item == null) ...[
            const SizedBox(height: 8),
            Text(error!, style: const TextStyle(color: Color(0xFFDC2626))),
          ],
          const SizedBox(height: 12),
          FilledButton(onPressed: looking ? null : _lookup, child: Text(looking ? 'Looking up…' : 'Check cover')),
          if (item != null) ...[
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: HtColors.line)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.productName, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
                  Text('Serial ${item.serial}', style: const TextStyle(color: HtColors.muted)),
                  const SizedBox(height: 8),
                  Text(_statusCopy(item.status), style: const TextStyle(color: HtColors.primary, fontWeight: FontWeight.w700)),
                  Text(
                    'Cover ${DateFormat.yMMMd().format(item.startDate.toLocal())} – ${DateFormat.yMMMd().format(item.endDate.toLocal())}',
                    style: const TextStyle(color: HtColors.muted),
                  ),
                  if (item.openClaimStatus != null) ...[
                    const SizedBox(height: 10),
                    Text('${_statusCopy(item.openClaimStatus!)}. Keep this phone nearby — staff will call to arrange a visit or parts.'),
                  ],
                  if (submitted) ...[
                    const SizedBox(height: 10),
                    const Text('Claim received. We will call this number from the showroom.', style: TextStyle(color: Color(0xFF047857), fontWeight: FontWeight.w600)),
                  ],
                  if (item.canClaim && !submitted) ...[
                    const SizedBox(height: 16),
                    TextField(
                      controller: description,
                      maxLines: 4,
                      decoration: const InputDecoration(labelText: 'What is wrong?', hintText: 'When it started, what you see or hear, and whether it is installed.'),
                    ),
                    if (error != null) ...[
                      const SizedBox(height: 8),
                      Text(error!, style: const TextStyle(color: Color(0xFFDC2626))),
                    ],
                    const SizedBox(height: 12),
                    FilledButton(onPressed: sending ? null : _claim, child: Text(sending ? 'Sending…' : 'Send claim')),
                  ],
                ],
              ),
            ),
          ],
          const SizedBox(height: 20),
          TextButton(
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ReturnsScreen())),
            child: const Text('Unused boxed goods may still be exchanged within 7 days. Return and exchange'),
          ),
        ],
      ),
    );
  }
}
