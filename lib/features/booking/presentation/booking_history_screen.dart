import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/enums/booking_status.dart';
import '../../../core/providers/data_providers.dart';
import '../../../core/providers/repository_providers.dart';
import '../../../core/utils/currency.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/status_chip.dart';

class BookingHistoryScreen extends ConsumerWidget {
  const BookingHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookings = ref.watch(userBookingsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Bookings')),
      body: AsyncValueView(
        value: bookings,
        data: (items) {
          if (items.isEmpty) return const Center(child: Text('No bookings yet.'));
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final booking = items[index];
              return Card(
                child: ListTile(
                  title: Text(booking.serviceName, style: const TextStyle(fontWeight: FontWeight.w800)),
                  subtitle: Text('${booking.bookingTime} | ${Currency.format(booking.totalPrice)}'),
                  leading: StatusChip(status: booking.status),
                  trailing: PopupMenuButton<String>(
                    onSelected: (value) async {
                      if (value == 'map') await launchUrl(Uri.parse(booking.googleMapsUrl));
                      if (value == 'cancel') {
                        await ref.read(bookingRepositoryProvider).updateStatus(booking.id, BookingStatus.cancelled);
                      }
                      if (value == 'rebook') context.push('/book/${booking.serviceId}');
                    },
                    itemBuilder: (_) => [
                      const PopupMenuItem(value: 'map', child: Text('Open map')),
                      const PopupMenuItem(value: 'rebook', child: Text('Rebook')),
                      if (booking.status == BookingStatus.pending)
                        const PopupMenuItem(value: 'cancel', child: Text('Cancel')),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
