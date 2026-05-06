import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/providers/app_providers.dart';
import 'core/providers/firebase_providers.dart';
import 'core/providers/repository_providers.dart';
import 'core/services/notification_service.dart';
import 'core/theme/app_theme.dart';
import 'router.dart';

class CleanHomeApp extends ConsumerWidget {
  const CleanHomeApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(authStateProvider, (previous, next) async {
      final user = next.valueOrNull;
      if (user == null) return;
      final token = await NotificationService.instance.fcmToken();
      if (token != null) {
        await ref.read(userRepositoryProvider).saveFcmToken(user.uid, token);
      }
    });
    final mode = ref.watch(themeModeProvider);
    return MaterialApp.router(
      title: 'CleanHome Services',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: mode,
      routerConfig: ref.watch(routerProvider),
    );
  }
}
