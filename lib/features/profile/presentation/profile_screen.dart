import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/providers/data_providers.dart';
import '../../../core/providers/repository_providers.dart';
import '../../../core/services/location_service.dart';
import '../../../core/widgets/async_value_view.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProfileProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            onPressed: () async {
              await ref.read(authRepositoryProvider).signOut();
              if (context.mounted) context.go('/login');
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: AsyncValueView(
        value: user,
        data: (profile) {
          if (profile == null) return const Center(child: Text('Profile not found.'));
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Center(
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 54,
                      backgroundImage: profile.profileImageUrl.isEmpty ? null : NetworkImage(profile.profileImageUrl),
                      child: profile.profileImageUrl.isEmpty ? const Icon(Icons.person, size: 54) : null,
                    ),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: IconButton.filled(
                        tooltip: 'Upload profile image',
                        onPressed: () async {
                          final picked = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 82);
                          if (picked == null) return;
                          final bytes = await picked.readAsBytes();
                          final url = await ref.read(storageRepositoryProvider).uploadBytes(
                                path: 'users/${profile.id}/profile.jpg',
                                bytes: bytes,
                                contentType: 'image/jpeg',
                              );
                          await ref.read(userRepositoryProvider).updateUser(profile.id, {'profileImageUrl': url});
                        },
                        icon: const Icon(Icons.camera_alt_outlined),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              _EditableTile(label: 'Full name', value: profile.fullName, onSave: (value) => ref.read(userRepositoryProvider).updateUser(profile.id, {'fullName': value})),
              _EditableTile(label: 'Mobile number', value: profile.mobile, onSave: (value) => ref.read(userRepositoryProvider).updateUser(profile.id, {'mobile': value})),
              _EditableTile(label: 'Address', value: profile.address, maxLines: 3, onSave: (value) => ref.read(userRepositoryProvider).updateUser(profile.id, {'address': value})),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () async {
                  final location = await LocationService().currentLocation();
                  await ref.read(userRepositoryProvider).updateUser(profile.id, {
                    'latitude': location.latitude,
                    'longitude': location.longitude,
                    'googleMapsUrl': location.googleMapsUrl,
                  });
                },
                icon: const Icon(Icons.my_location),
                label: const Text('Save default GPS location'),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _EditableTile extends StatelessWidget {
  const _EditableTile({required this.label, required this.value, required this.onSave, this.maxLines = 1});

  final String label;
  final String value;
  final int maxLines;
  final Future<void> Function(String value) onSave;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(label),
        subtitle: Text(value.isEmpty ? 'Not set' : value),
        trailing: const Icon(Icons.edit_outlined),
        onTap: () async {
          final controller = TextEditingController(text: value);
          final result = await showDialog<String>(
            context: context,
            builder: (context) => AlertDialog(
              title: Text(label),
              content: TextField(controller: controller, maxLines: maxLines),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                FilledButton(onPressed: () => Navigator.pop(context, controller.text.trim()), child: const Text('Save')),
              ],
            ),
          );
          if (result != null) await onSave(result);
        },
      ),
    );
  }
}
