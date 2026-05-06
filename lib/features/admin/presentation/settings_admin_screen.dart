import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/data_providers.dart';
import '../../../core/providers/repository_providers.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../models/app_settings.dart';

class SettingsAdminScreen extends ConsumerWidget {
  const SettingsAdminScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appSettingsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: AsyncValueView(
        value: settings,
        data: (item) => _SettingsForm(settings: item),
      ),
    );
  }
}

class _SettingsForm extends ConsumerStatefulWidget {
  const _SettingsForm({required this.settings});

  final AppSettings settings;

  @override
  ConsumerState<_SettingsForm> createState() => _SettingsFormState();
}

class _SettingsFormState extends ConsumerState<_SettingsForm> {
  late final TextEditingController _tax;
  late final TextEditingController _radius;
  late final TextEditingController _slots;
  late final TextEditingController _rules;

  @override
  void initState() {
    super.initState();
    _tax = TextEditingController(text: widget.settings.taxPercent.toString());
    _radius = TextEditingController(text: widget.settings.serviceRadiusKm.toString());
    _slots = TextEditingController(text: widget.settings.timeSlots.join(', '));
    _rules = TextEditingController(text: widget.settings.cancellationRules);
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        TextField(controller: _tax, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Tax percent')),
        const SizedBox(height: 12),
        TextField(controller: _radius, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Service radius km')),
        const SizedBox(height: 12),
        TextField(controller: _slots, decoration: const InputDecoration(labelText: 'Booking time slots')),
        const SizedBox(height: 12),
        TextField(controller: _rules, maxLines: 4, decoration: const InputDecoration(labelText: 'Cancellation rules')),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: () async {
            await ref.read(settingsRepositoryProvider).save(
                  AppSettings(
                    taxPercent: double.tryParse(_tax.text) ?? 0,
                    serviceRadiusKm: double.tryParse(_radius.text) ?? 12,
                    timeSlots: _slots.text.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList(),
                    cancellationRules: _rules.text.trim(),
                  ),
                );
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Settings saved.')));
            }
          },
          child: const Text('Save settings'),
        ),
      ],
    );
  }
}
