import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/data_providers.dart';
import '../../../core/providers/repository_providers.dart';
import '../../../core/widgets/async_value_view.dart';

class UsersAdminScreen extends ConsumerWidget {
  const UsersAdminScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final users = ref.watch(adminUsersProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('User Management')),
      body: AsyncValueView(
        value: users,
        data: (items) => ListView.separated(
          padding: const EdgeInsets.all(24),
          itemCount: items.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final user = items[index];
            return Card(
              child: ListTile(
                leading: CircleAvatar(backgroundImage: user.profileImageUrl.isEmpty ? null : NetworkImage(user.profileImageUrl), child: user.profileImageUrl.isEmpty ? const Icon(Icons.person_outline) : null),
                title: Text(user.fullName, style: const TextStyle(fontWeight: FontWeight.w800)),
                subtitle: Text('${user.email}\n${user.mobile}'),
                trailing: Switch(
                  value: user.isActive,
                  onChanged: (value) => ref.read(userRepositoryProvider).setActive(user.id, value),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
