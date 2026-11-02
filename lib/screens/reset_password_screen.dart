import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../api/client.dart';
import '../state/auth_state.dart';
import '../theme.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key, this.token});
  final String? token;

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final formKey = GlobalKey<FormState>();
  late final token = TextEditingController(text: widget.token ?? '');
  final password = TextEditingController();
  final confirm = TextEditingController();
  String? error;
  bool submitting = false;

  @override
  void dispose() {
    token.dispose();
    password.dispose();
    confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!formKey.currentState!.validate()) return;
    setState(() {
      submitting = true;
      error = null;
    });
    try {
      await context.read<AuthState>().resetPassword(token: token.text, password: password.text);
      if (!mounted) return;
      Navigator.of(context).popUntil((route) => route.isFirst);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Password updated. Sign in with the new password.')));
    } on ApiException catch (err) {
      setState(() => error = err.message);
    } catch (err) {
      setState(() => error = err.toString());
    } finally {
      if (mounted) setState(() => submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New password')),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Use at least 8 characters. You will sign in again after this.',
              style: TextStyle(color: HtColors.muted, height: 1.4),
            ),
            if (widget.token == null || widget.token!.isEmpty) ...[
              const SizedBox(height: 16),
              TextFormField(
                controller: token,
                decoration: const InputDecoration(labelText: 'Reset code'),
                validator: (value) => (value == null || value.trim().length < 20) ? 'Paste the reset code from your email' : null,
              ),
            ],
            const SizedBox(height: 12),
            TextFormField(
              controller: password,
              obscureText: true,
              autofillHints: const [AutofillHints.newPassword],
              decoration: const InputDecoration(labelText: 'New password'),
              validator: (value) => (value == null || value.length < 8) ? 'Use at least 8 characters' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: confirm,
              obscureText: true,
              autofillHints: const [AutofillHints.newPassword],
              decoration: const InputDecoration(labelText: 'Confirm password'),
              validator: (value) => value != password.text ? 'The two passwords do not match' : null,
              onFieldSubmitted: (_) => submitting ? null : _submit(),
            ),
            if (error != null) ...[
              const SizedBox(height: 12),
              Text(error!, style: const TextStyle(color: Color(0xFFDC2626))),
            ],
            const SizedBox(height: 20),
            FilledButton(onPressed: submitting ? null : _submit, child: Text(submitting ? 'Saving…' : 'Save password')),
          ],
        ),
      ),
    );
  }
}
