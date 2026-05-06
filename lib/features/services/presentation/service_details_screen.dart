import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/enums/pricing_type.dart';
import '../../../core/providers/data_providers.dart';
import '../../../core/utils/currency.dart';
import '../../../core/widgets/async_value_view.dart';

class ServiceDetailsScreen extends ConsumerWidget {
  const ServiceDetailsScreen({required this.serviceId, super.key});

  final String serviceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final service = ref.watch(serviceByIdProvider(serviceId));
    return Scaffold(
      appBar: AppBar(title: const Text('Service details')),
      body: AsyncValueView(
        value: service,
        data: (item) {
          if (item == null) return const Center(child: Text('Service not found.'));
          final price = item.pricingType == PricingType.flat
              ? Currency.format(item.flatPrice)
              : '${Currency.format(item.pricePerSqFt)} per sq.ft';
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              AspectRatio(
                aspectRatio: 16 / 9,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: item.imageUrl.isEmpty
                      ? Container(color: Theme.of(context).colorScheme.secondaryContainer, child: const Icon(Icons.cleaning_services, size: 64))
                      : CachedNetworkImage(imageUrl: item.imageUrl, fit: BoxFit.cover),
                ),
              ),
              const SizedBox(height: 18),
              Text(item.name, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900)),
              const SizedBox(height: 8),
              Text(item.description),
              const SizedBox(height: 18),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  Chip(avatar: const Icon(Icons.currency_rupee), label: Text(price)),
                  Chip(avatar: const Icon(Icons.schedule), label: Text('${item.durationMinutes} min')),
                  Chip(avatar: const Icon(Icons.sell_outlined), label: Text(item.pricingType.label)),
                ],
              ),
              const SizedBox(height: 18),
              if (item.terms.isNotEmpty) ...[
                Text('Terms & instructions', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                Text(item.terms),
                const SizedBox(height: 22),
              ],
              FilledButton.icon(
                onPressed: () => context.push('/book/${item.id}'),
                icon: const Icon(Icons.event_available),
                label: const Text('Book service'),
              ),
            ],
          );
        },
      ),
    );
  }
}
