import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/repository_providers.dart';
import '../../../core/utils/validators.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key, this.isAdminIntent = false});

  final bool isAdminIntent;

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final credential = await ref.read(authRepositoryProvider).signInWithEmail(_email.text, _password.text);
      if (widget.isAdminIntent) {
        final ok = await ref.read(adminRepositoryProvider).isActiveAdmin(credential.user!.uid);
        if (!ok) throw StateError('You are not authorized as an admin.');
        if (mounted) context.go('/admin');
      } else if (mounted) {
        context.go('/');
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString())));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.spa, size: 46, color: Theme.of(context).colorScheme.primary),
                      const SizedBox(height: 16),
                      Text(
                        widget.isAdminIntent ? 'Admin Login' : 'Welcome to CleanHome',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 28),
                      TextFormField(
                        controller: _email,
                        validator: Validators.email,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(prefixIcon: Icon(Icons.mail_outline), labelText: 'Email'),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _password,
                        validator: (value) => Validators.required(value, 'Password'),
                        obscureText: true,
                        decoration: const InputDecoration(prefixIcon: Icon(Icons.lock_outline), labelText: 'Password'),
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(onPressed: () => context.go('/forgot'), child: const Text('Forgot password?')),
                      ),
                      FilledButton(
                        onPressed: _loading ? null : _submit,
                        child: _loading ? const CircularProgressIndicator.adaptive() : const Text('Login'),
                      ),
                      const SizedBox(height: 12),
                      if (!widget.isAdminIntent)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            TextButton(onPressed: () => context.go('/register'), child: const Text('Create account')),
                            TextButton(onPressed: () => context.go('/phone'), child: const Text('Mobile login')),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
