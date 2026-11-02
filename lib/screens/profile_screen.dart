import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../api/client.dart';
import '../state/auth_state.dart';
import '../theme.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final formKey = GlobalKey<FormState>();
  final passwordKey = GlobalKey<FormState>();
  final name = TextEditingController();
  final email = TextEditingController();
  final phone = TextEditingController();
  final currentPassword = TextEditingController();
  final newPassword = TextEditingController();
  final confirmPassword = TextEditingController();
  String? error;
  String? notice;
  bool saving = false;
  bool savingPassword = false;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthState>().user;
    name.text = user?.name ?? '';
    email.text = user?.email ?? '';
    phone.text = user?.phone ?? '';
  }

  @override
  void dispose() {
    name.dispose();
    email.dispose();
    phone.dispose();
    currentPassword.dispose();
    newPassword.dispose();
    confirmPassword.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (!formKey.currentState!.validate()) return;
    setState(() {
      saving = true;
      error = null;
      notice = null;
    });
    try {
      await context.read<AuthState>().updateProfile(name: name.text, email: email.text, phone: phone.text);
      if (mounted) setState(() => notice = 'Profile saved.');
    } on ApiException catch (err) {
      setState(() => error = err.message);
    } catch (err) {
      setState(() => error = err.toString());
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Future<void> _savePassword() async {
    if (!passwordKey.currentState!.validate()) return;
    setState(() {
      savingPassword = true;
      error = null;
      notice = null;
    });
    try {
      await context.read<AuthState>().changePassword(currentPassword: currentPassword.text, newPassword: newPassword.text);
      currentPassword.clear();
      newPassword.clear();
      confirmPassword.clear();
      if (mounted) setState(() => notice = 'Password updated.');
    } on ApiException catch (err) {
      setState(() => error = err.message);
    } catch (err) {
      setState(() => error = err.toString());
    } finally {
      if (mounted) setState(() => savingPassword = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit profile')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Your details', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: HtColors.ink)),
                const SizedBox(height: 4),
                const Text('Used for orders and password recovery.', style: TextStyle(color: HtColors.muted)),
                const SizedBox(height: 12),
                TextFormField(
                  controller: name,
                  textCapitalization: TextCapitalization.words,
                  autofillHints: const [AutofillHints.name],
                  decoration: const InputDecoration(labelText: 'Name'),
                  validator: (value) => (value == null || value.trim().isEmpty) ? 'Enter your name' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: email,
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  decoration: const InputDecoration(labelText: 'Email'),
                  validator: (value) => (value == null || !value.contains('@')) ? 'Enter a valid email' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: phone,
                  keyboardType: TextInputType.phone,
                  autofillHints: const [AutofillHints.telephoneNumber],
                  decoration: const InputDecoration(labelText: 'Phone (optional)'),
                ),
                const SizedBox(height: 16),
                FilledButton(onPressed: saving ? null : _saveProfile, child: Text(saving ? 'Saving…' : 'Save profile')),
              ],
            ),
          ),
          const SizedBox(height: 28),
          Form(
            key: passwordKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Change password', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: HtColors.ink)),
                const SizedBox(height: 12),
                TextFormField(
                  controller: currentPassword,
                  obscureText: true,
                  autofillHints: const [AutofillHints.password],
                  decoration: const InputDecoration(labelText: 'Current password'),
                  validator: (value) => (value == null || value.length < 8) ? 'Enter your current password' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: newPassword,
                  obscureText: true,
                  autofillHints: const [AutofillHints.newPassword],
                  decoration: const InputDecoration(labelText: 'New password'),
                  validator: (value) => (value == null || value.length < 8) ? 'Use at least 8 characters' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: confirmPassword,
                  obscureText: true,
                  autofillHints: const [AutofillHints.newPassword],
                  decoration: const InputDecoration(labelText: 'Confirm new password'),
                  validator: (value) => value != newPassword.text ? 'The two passwords do not match' : null,
                ),
                const SizedBox(height: 16),
                FilledButton(onPressed: savingPassword ? null : _savePassword, child: Text(savingPassword ? 'Updating…' : 'Update password')),
              ],
            ),
          ),
          if (error != null) ...[
            const SizedBox(height: 16),
            Text(error!, style: const TextStyle(color: Color(0xFFDC2626))),
          ],
          if (notice != null) ...[
            const SizedBox(height: 16),
            Text(notice!, style: const TextStyle(color: Color(0xFF047857))),
          ],
        ],
      ),
    );
  }
}
