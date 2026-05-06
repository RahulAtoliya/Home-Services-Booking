import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/repository_providers.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/utils/validators.dart';
import '../../../models/app_user.dart';

class PhoneLoginScreen extends ConsumerStatefulWidget {
  const PhoneLoginScreen({super.key});

  @override
  ConsumerState<PhoneLoginScreen> createState() => _PhoneLoginScreenState();
}

class _PhoneLoginScreenState extends ConsumerState<PhoneLoginScreen> {
  final _phone = TextEditingController(text: '+91');
  final _otp = TextEditingController();
  String? _verificationId;
  bool _loading = false;

  @override
  void dispose() {
    _phone.dispose();
    _otp.dispose();
    super.dispose();
  }

  Future<void> _sendOtp() async {
    setState(() => _loading = true);
    try {
      final id = await ref.read(authRepositoryProvider).sendPhoneOtp(_phone.text.trim());
      setState(() => _verificationId = id);
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _verify() async {
    if (_verificationId == null) return;
    final credential = await ref.read(authRepositoryProvider).confirmPhoneOtp(_verificationId!, _otp.text.trim());
    final user = credential.user;
    if (user != null) {
      final token = await NotificationService.instance.fcmToken();
      await ref.read(userRepositoryProvider).upsertUser(
            AppUser(
              id: user.uid,
              fullName: user.displayName ?? '',
              mobile: _phone.text.trim(),
              email: user.email ?? '',
              fcmToken: token ?? '',
              isActive: true,
            ),
          );
    }
    if (mounted) context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mobile login')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(controller: _phone, validator: Validators.mobile, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Mobile number')),
                const SizedBox(height: 12),
                FilledButton(onPressed: _loading ? null : _sendOtp, child: const Text('Send OTP')),
                if (_verificationId != null) ...[
                  const SizedBox(height: 24),
                  TextField(controller: _otp, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'OTP')),
                  const SizedBox(height: 12),
                  FilledButton(onPressed: _verify, child: const Text('Verify and continue')),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
