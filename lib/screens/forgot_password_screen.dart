import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../api/client.dart';
import '../state/auth_state.dart';
import '../theme.dart';
import 'reset_password_screen.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final formKey = GlobalKey<FormState>();
  final email = TextEditingController();
  String? error;
  String? notice;
  bool submitting = false;

  @override
  void dispose() {
    email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!formKey.currentState!.validate()) return;
    setState(() {
      submitting = true;
      error = null;
      notice = null;
    });
    try {
      final data = await context.read<AuthState>().forgotPassword(email.text);
      final token = data['token'] as String?;
      if (!mounted) return;
      if (token != null && token.isNotEmpty) {
        await Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => ResetPasswordScreen(token: token)),
        );
        return;
      }
      setState(() => notice = 'If that email is registered, check your inbox for a reset link. It expires in 1 hour.');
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
      appBar: AppBar(title: const Text('Forgot password')),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Enter the email on your account. If it matches, you can choose a new password next.',
              style: TextStyle(color: HtColors.muted, height: 1.4),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: email,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.email],
              decoration: const InputDecoration(labelText: 'Email'),
              validator: (value) => (value == null || !value.contains('@')) ? 'Enter your email' : null,
              onFieldSubmitted: (_) => submitting ? null : _submit(),
            ),
            if (error != null) ...[
              const SizedBox(height: 12),
              Text(error!, style: const TextStyle(color: Color(0xFFDC2626))),
            ],
            if (notice != null) ...[
              const SizedBox(height: 12),
              Text(notice!, style: const TextStyle(color: Color(0xFF047857), height: 1.4)),
            ],
            const SizedBox(height: 20),
            FilledButton(onPressed: submitting ? null : _submit, child: Text(submitting ? 'Checking…' : 'Continue')),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ResetPasswordScreen())),
              child: const Text('I already have a reset code'),
            ),
          ],
        ),
      ),
    );
  }
}
