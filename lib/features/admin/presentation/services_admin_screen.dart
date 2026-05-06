import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/enums/pricing_type.dart';
import '../../../core/providers/data_providers.dart';
import '../../../core/providers/repository_providers.dart';
import '../../../core/utils/currency.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../models/service.dart';
import '../../../models/service_category.dart';

class ServicesAdminScreen extends ConsumerWidget {
  const ServicesAdminScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final services = ref.watch(allServicesProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Service Management'),
        actions: [
          OutlinedButton.icon(
            onPressed: () => showDialog<void>(context: context, builder: (_) => const _CategoryDialog()),
            icon: const Icon(Icons.category_outlined),
            label: const Text('Add category'),
          ),
          const SizedBox(width: 8),
          FilledButton.icon(
            onPressed: () => showDialog<void>(context: context, builder: (_) => const _ServiceDialog()),
            icon: const Icon(Icons.add),
            label: const Text('Add service'),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: AsyncValueView(
        value: services,
        data: (items) => ListView.separated(
          padding: const EdgeInsets.all(24),
          itemBuilder: (context, index) {
            final service = items[index];
            return Card(
              child: ListTile(
                leading: CircleAvatar(child: Text(service.name.isEmpty ? '?' : service.name[0])),
                title: Text(service.name, style: const TextStyle(fontWeight: FontWeight.w800)),
                subtitle: Text('${service.pricingType.label} | ${service.pricingType == PricingType.flat ? Currency.format(service.flatPrice) : '${Currency.format(service.pricePerSqFt)}/sq.ft'}'),
                trailing: Wrap(
                  spacing: 8,
                  children: [
                    Switch(
                      value: service.isActive,
                      onChanged: (value) => ref.read(serviceRepositoryProvider).saveService(
                            Service(
                              id: service.id,
                              categoryId: service.categoryId,
                              name: service.name,
                              description: service.description,
                              pricingType: service.pricingType,
                              flatPrice: service.flatPrice,
                              pricePerSqFt: service.pricePerSqFt,
                              durationMinutes: service.durationMinutes,
                              isActive: value,
                              imageUrl: service.imageUrl,
                              terms: service.terms,
                              isPopular: service.isPopular,
                            ),
                          ),
                    ),
                    IconButton(tooltip: 'Edit', onPressed: () => showDialog<void>(context: context, builder: (_) => _ServiceDialog(service: service)), icon: const Icon(Icons.edit_outlined)),
                    IconButton(tooltip: 'Delete', onPressed: () => ref.read(serviceRepositoryProvider).deleteService(service.id), icon: const Icon(Icons.delete_outline)),
                  ],
                ),
              ),
            );
          },
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemCount: items.length,
        ),
      ),
    );
  }
}

class _CategoryDialog extends ConsumerStatefulWidget {
  const _CategoryDialog();

  @override
  ConsumerState<_CategoryDialog> createState() => _CategoryDialogState();
}

class _CategoryDialogState extends ConsumerState<_CategoryDialog> {
  final _name = TextEditingController();
  final _icon = TextEditingController(text: 'cleaning_services');
  final _sort = TextEditingController(text: '10');

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add category'),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: _name, decoration: const InputDecoration(labelText: 'Category name')),
            const SizedBox(height: 10),
            TextField(controller: _icon, decoration: const InputDecoration(labelText: 'Material icon name')),
            const SizedBox(height: 10),
            TextField(controller: _sort, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Sort order')),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(
          onPressed: () async {
            await ref.read(serviceRepositoryProvider).saveCategory(
                  ServiceCategory(
                    id: _name.text.trim().toLowerCase().replaceAll(' ', '-'),
                    name: _name.text.trim(),
                    iconName: _icon.text.trim(),
                    isActive: true,
                    sortOrder: int.tryParse(_sort.text) ?? 10,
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

class _ServiceDialog extends ConsumerStatefulWidget {
  const _ServiceDialog({this.service});

  final Service? service;

  @override
  ConsumerState<_ServiceDialog> createState() => _ServiceDialogState();
}

class _ServiceDialogState extends ConsumerState<_ServiceDialog> {
  final _name = TextEditingController();
  final _category = TextEditingController();
  final _description = TextEditingController();
  final _flat = TextEditingController();
  final _sqft = TextEditingController();
  final _duration = TextEditingController(text: '60');
  final _terms = TextEditingController();
  String _imageUrl = '';
  PricingType _pricingType = PricingType.flat;
  bool _active = true;
  bool _popular = false;

  @override
  void initState() {
    super.initState();
    final service = widget.service;
    if (service != null) {
      _name.text = service.name;
      _category.text = service.categoryId;
      _description.text = service.description;
      _flat.text = service.flatPrice.toStringAsFixed(0);
      _sqft.text = service.pricePerSqFt.toStringAsFixed(0);
      _duration.text = service.durationMinutes.toString();
      _terms.text = service.terms;
      _imageUrl = service.imageUrl;
      _pricingType = service.pricingType;
      _active = service.isActive;
      _popular = service.isPopular;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.service == null ? 'Add service' : 'Edit service'),
      content: SizedBox(
        width: 560,
        child: SingleChildScrollView(
          child: Column(
            children: [
              TextField(controller: _name, decoration: const InputDecoration(labelText: 'Service name')),
              const SizedBox(height: 10),
              TextField(controller: _category, decoration: const InputDecoration(labelText: 'Category ID')),
              const SizedBox(height: 10),
              TextField(controller: _description, maxLines: 3, decoration: const InputDecoration(labelText: 'Description')),
              const SizedBox(height: 10),
              DropdownButtonFormField<PricingType>(
                value: _pricingType,
                decoration: const InputDecoration(labelText: 'Pricing type'),
                items: PricingType.values.map((type) => DropdownMenuItem(value: type, child: Text(type.label))).toList(),
                onChanged: (value) => setState(() => _pricingType = value ?? PricingType.flat),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: TextField(controller: _flat, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Flat price'))),
                  const SizedBox(width: 10),
                  Expanded(child: TextField(controller: _sqft, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Price per sq.ft'))),
                ],
              ),
              const SizedBox(height: 10),
              TextField(controller: _duration, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Duration minutes')),
              const SizedBox(height: 10),
              TextField(controller: _terms, maxLines: 3, decoration: const InputDecoration(labelText: 'Terms & instructions')),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () async {
                  final picked = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 84);
                  if (picked == null) return;
                  final bytes = await picked.readAsBytes();
                  final url = await ref.read(storageRepositoryProvider).uploadBytes(
                        path: 'services/${DateTime.now().millisecondsSinceEpoch}.jpg',
                        bytes: bytes,
                        contentType: 'image/jpeg',
                      );
                  setState(() => _imageUrl = url);
                },
                icon: const Icon(Icons.upload_outlined),
                label: Text(_imageUrl.isEmpty ? 'Upload service image' : 'Image uploaded'),
              ),
              SwitchListTile(value: _active, onChanged: (v) => setState(() => _active = v), title: const Text('Active')),
              SwitchListTile(value: _popular, onChanged: (v) => setState(() => _popular = v), title: const Text('Popular')),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(
          onPressed: () async {
            await ref.read(serviceRepositoryProvider).saveService(
                  Service(
                    id: widget.service?.id ?? '',
                    categoryId: _category.text.trim(),
                    name: _name.text.trim(),
                    description: _description.text.trim(),
                    pricingType: _pricingType,
                    flatPrice: double.tryParse(_flat.text) ?? 0,
                    pricePerSqFt: double.tryParse(_sqft.text) ?? 0,
                    durationMinutes: int.tryParse(_duration.text) ?? 60,
                    isActive: _active,
                    imageUrl: _imageUrl,
                    terms: _terms.text.trim(),
                    isPopular: _popular,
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
