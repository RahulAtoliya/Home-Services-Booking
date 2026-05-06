import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/repository_providers.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/utils/validators.dart';
import '../../../models/app_user.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _mobile = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _name.dispose();
    _mobile.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final credential = await ref.read(authRepositoryProvider).registerWithEmail(_email.text, _password.text);
      final token = await NotificationService.instance.fcmToken();
      await ref.read(userRepositoryProvider).upsertUser(
            AppUser(
              id: credential.user!.uid,
              fullName: _name.text.trim(),
              mobile: _mobile.text.trim(),
              email: _email.text.trim(),
              fcmToken: token ?? '',
              isActive: true,
            ),
          );
      if (mounted) context.go('/');
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create account')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(controller: _name, validator: (v) => Validators.required(v, 'Full name'), decoration: const InputDecoration(labelText: 'Full name', prefixIcon: Icon(Icons.person_outline))),
                  const SizedBox(height: 14),
                  TextFormField(controller: _mobile, validator: Validators.mobile, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Mobile number', prefixIcon: Icon(Icons.phone_outlined))),
                  const SizedBox(height: 14),
                  TextFormField(controller: _email, validator: Validators.email, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.mail_outline))),
                  const SizedBox(height: 14),
                  TextFormField(controller: _password, validator: (v) => (v ?? '').length < 8 ? 'Use at least 8 characters' : null, obscureText: true, decoration: const InputDecoration(labelText: 'Password', prefixIcon: Icon(Icons.lock_outline))),
                  const SizedBox(height: 22),
                  FilledButton(onPressed: _loading ? null : _register, child: _loading ? const CircularProgressIndicator.adaptive() : const Text('Register')),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
