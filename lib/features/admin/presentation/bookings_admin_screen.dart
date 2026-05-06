import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/enums/booking_status.dart';
import '../../../core/providers/data_providers.dart';
import '../../../core/providers/repository_providers.dart';
import '../../../core/utils/currency.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/status_chip.dart';

class BookingsAdminScreen extends ConsumerStatefulWidget {
  const BookingsAdminScreen({super.key});

  @override
  ConsumerState<BookingsAdminScreen> createState() => _BookingsAdminScreenState();
}

class _BookingsAdminScreenState extends ConsumerState<BookingsAdminScreen> {
  BookingStatus? _filter;

  @override
  Widget build(BuildContext context) {
    final bookings = ref.watch(adminBookingsProvider(_filter));
    final staff = ref.watch(serviceMenProvider).valueOrNull ?? [];
    return Scaffold(
      appBar: AppBar(
        title: const Text('Booking Management'),
        actions: [
          DropdownButton<BookingStatus?>(
            value: _filter,
            hint: const Text('All statuses'),
            items: [
              const DropdownMenuItem<BookingStatus?>(child: Text('All statuses')),
              ...BookingStatus.values.map((status) => DropdownMenuItem(value: status, child: Text(status.label))),
            ],
            onChanged: (value) => setState(() => _filter = value),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: AsyncValueView(
        value: bookings,
        data: (items) => ListView.separated(
          padding: const EdgeInsets.all(24),
          itemBuilder: (context, index) {
            final booking = items[index];
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  runSpacing: 12,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    SizedBox(
                      width: 280,
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(booking.serviceName, style: const TextStyle(fontWeight: FontWeight.w800)),
                        subtitle: Text('${booking.userName} | ${booking.userMobile}\n${booking.bookingTime} | ${Currency.format(booking.totalPrice)}'),
                      ),
                    ),
                    StatusChip(status: booking.status),
                    Wrap(
                      spacing: 8,
                      children: [
                        IconButton(tooltip: 'Open map', onPressed: () => launchUrl(Uri.parse(booking.googleMapsUrl)), icon: const Icon(Icons.map_outlined)),
                        DropdownButton<BookingStatus>(
                          value: booking.status,
                          items: BookingStatus.values.map((status) => DropdownMenuItem(value: status, child: Text(status.label))).toList(),
                          onChanged: (status) {
                            if (status != null) ref.read(bookingRepositoryProvider).updateStatus(booking.id, status);
                          },
                        ),
                        DropdownButton<String>(
                          value: booking.assignedServiceManId.isEmpty ? null : booking.assignedServiceManId,
                          hint: const Text('Assign staff'),
                          items: staff.map((man) => DropdownMenuItem(value: man.id, child: Text(man.name))).toList(),
                          onChanged: (id) {
                            if (id != null) ref.read(bookingRepositoryProvider).assignServiceMan(booking.id, id);
                          },
                        ),
                      ],
                    ),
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
