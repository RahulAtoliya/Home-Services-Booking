import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/data_providers.dart';
import '../../../core/providers/repository_providers.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../models/service_man.dart';

class StaffAdminScreen extends ConsumerWidget {
  const StaffAdminScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final staff = ref.watch(serviceMenProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Service Man Management'),
        actions: [
          FilledButton.icon(
            onPressed: () => showDialog<void>(context: context, builder: (_) => const _StaffDialog()),
            icon: const Icon(Icons.add),
            label: const Text('Add staff'),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: AsyncValueView(
        value: staff,
        data: (items) => ListView.separated(
          padding: const EdgeInsets.all(24),
          itemCount: items.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final man = items[index];
            return Card(
              child: ListTile(
                leading: const CircleAvatar(child: Icon(Icons.engineering_outlined)),
                title: Text(man.name, style: const TextStyle(fontWeight: FontWeight.w800)),
                subtitle: Text('${man.mobile}\n${man.skills.join(', ')}'),
                trailing: Wrap(
                  spacing: 8,
                  children: [
                    Switch(
                      value: man.isActive,
                      onChanged: (value) => ref.read(serviceManRepositoryProvider).save(
                            ServiceMan(id: man.id, name: man.name, mobile: man.mobile, skills: man.skills, isAvailable: man.isAvailable, isActive: value, assignedJobs: man.assignedJobs),
                          ),
                    ),
                    IconButton(onPressed: () => showDialog<void>(context: context, builder: (_) => _StaffDialog(man: man)), icon: const Icon(Icons.edit_outlined)),
                    IconButton(onPressed: () => ref.read(serviceManRepositoryProvider).delete(man.id), icon: const Icon(Icons.delete_outline)),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _StaffDialog extends ConsumerStatefulWidget {
  const _StaffDialog({this.man});

  final ServiceMan? man;

  @override
  ConsumerState<_StaffDialog> createState() => _StaffDialogState();
}

class _StaffDialogState extends ConsumerState<_StaffDialog> {
  final _name = TextEditingController();
  final _mobile = TextEditingController();
  final _skills = TextEditingController();
  bool _available = true;
  bool _active = true;

  @override
  void initState() {
    super.initState();
    final man = widget.man;
    if (man != null) {
      _name.text = man.name;
      _mobile.text = man.mobile;
      _skills.text = man.skills.join(', ');
      _available = man.isAvailable;
      _active = man.isActive;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.man == null ? 'Add service man' : 'Edit service man'),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: _name, decoration: const InputDecoration(labelText: 'Name')),
            const SizedBox(height: 10),
            TextField(controller: _mobile, decoration: const InputDecoration(labelText: 'Mobile')),
            const SizedBox(height: 10),
            TextField(controller: _skills, decoration: const InputDecoration(labelText: 'Skills, comma separated')),
            SwitchListTile(value: _available, onChanged: (v) => setState(() => _available = v), title: const Text('Available')),
            SwitchListTile(value: _active, onChanged: (v) => setState(() => _active = v), title: const Text('Active')),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(
          onPressed: () async {
            await ref.read(serviceManRepositoryProvider).save(
                  ServiceMan(
                    id: widget.man?.id ?? '',
                    name: _name.text.trim(),
                    mobile: _mobile.text.trim(),
                    skills: _skills.text.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList(),
                    isAvailable: _available,
                    isActive: _active,
                    assignedJobs: widget.man?.assignedJobs ?? const [],
                  ),
                );
            if (context.mounted) Navigator.pop(context);
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
