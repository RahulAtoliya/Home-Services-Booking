import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/repository_providers.dart';

class AdminShell extends ConsumerWidget {
  const AdminShell({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = const [
      _AdminNav('Dashboard', Icons.dashboard_outlined, '/admin'),
      _AdminNav('Services', Icons.cleaning_services_outlined, '/admin/services'),
      _AdminNav('Bookings', Icons.event_available_outlined, '/admin/bookings'),
      _AdminNav('Users', Icons.people_outline, '/admin/users'),
      _AdminNav('Staff', Icons.engineering_outlined, '/admin/staff'),
      _AdminNav('Notify', Icons.campaign_outlined, '/admin/notifications'),
      _AdminNav('Settings', Icons.settings_outlined, '/admin/settings'),
    ];
    final path = GoRouterState.of(context).matchedLocation;
    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            extended: MediaQuery.sizeOf(context).width > 980,
            selectedIndex: _selectedIndex(items, path),
            leading: Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Icon(Icons.spa, color: Theme.of(context).colorScheme.primary),
            ),
            destinations: [
              for (final item in items)
                NavigationRailDestination(
                  icon: Icon(item.icon),
                  label: Text(item.label),
                ),
            ],
            onDestinationSelected: (index) => context.go(items[index].path),
          ),
          const VerticalDivider(width: 1),
          Expanded(child: child),
        ],
      ),
      floatingActionButton: FloatingActionButton.small(
        tooltip: 'Sign out',
        onPressed: () async => ref.read(authRepositoryProvider).signOut(),
        child: const Icon(Icons.logout),
      ),
    );
  }
}

int _selectedIndex(List<_AdminNav> items, String path) {
  final index = items.indexWhere((item) => item.path == path);
  return index < 0 ? 0 : index;
}

class _AdminNav {
  const _AdminNav(this.label, this.icon, this.path);
  final String label;
  final IconData icon;
  final String path;
}
