import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/firebase_providers.dart';
import '../../../core/providers/repository_providers.dart';
import '../../../models/admin_user.dart';

class AdminGuard extends ConsumerWidget {
  const AdminGuard({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authStateProvider).valueOrNull;
    if (auth == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final admin = ref.watch(_adminProvider(auth.uid));
    return admin.when(
      data: (value) {
        if (value?.isActive != true) {
          return Scaffold(
            body: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: const Text(
                  'This account is not authorized for the admin panel.',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          );
        }
        return child;
      },
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (error, stackTrace) => Scaffold(body: Center(child: Text(error.toString()))),
    );
  }
}

final _adminProvider = StreamProvider.family<AdminUser?, String>((ref, uid) {
  return ref.watch(adminRepositoryProvider).watchAdmin(uid);
});
