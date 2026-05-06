import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/enums/booking_status.dart';
import '../../../core/providers/data_providers.dart';
import '../../../core/utils/currency.dart';
import '../../../core/widgets/async_value_view.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookings = ref.watch(adminBookingsProvider(null));
    final users = ref.watch(adminUsersProvider);
    final services = ref.watch(allServicesProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard')),
      body: AsyncValueView(
        value: bookings,
        data: (bookingItems) {
          final userCount = users.valueOrNull?.length ?? 0;
          final serviceCount = services.valueOrNull?.length ?? 0;
          final pending = bookingItems.where((b) => b.status == BookingStatus.pending).length;
          final completed = bookingItems.where((b) => b.status == BookingStatus.completed).length;
          final revenue = bookingItems
              .where((b) => b.status == BookingStatus.completed)
              .fold<double>(0, (sum, booking) => sum + booking.totalPrice);
          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth > 1100 ? 5 : constraints.maxWidth > 720 ? 3 : 1;
                  return GridView.count(
                    crossAxisCount: columns,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 2.1,
                    children: [
                      _Metric('Users', '$userCount', Icons.people_outline),
                      _Metric('Services', '$serviceCount', Icons.cleaning_services_outlined),
                      _Metric('Pending', '$pending', Icons.pending_actions_outlined),
                      _Metric('Completed', '$completed', Icons.verified_outlined),
                      _Metric('Revenue', Currency.format(revenue), Icons.currency_rupee),
                    ],
                  );
                },
              ),
              const SizedBox(height: 20),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: SizedBox(
                    height: 280,
                    child: BarChart(
                      BarChartData(
                        gridData: const FlGridData(show: false),
                        borderData: FlBorderData(show: false),
                        titlesData: const FlTitlesData(leftTitles: AxisTitles(), topTitles: AxisTitles(), rightTitles: AxisTitles()),
                        barGroups: BookingStatus.values.indexed.map((entry) {
                          final count = bookingItems.where((b) => b.status == entry.$2).length.toDouble();
                          return BarChartGroupData(x: entry.$1, barRods: [
                            BarChartRodData(toY: count, color: Theme.of(context).colorScheme.primary, borderRadius: BorderRadius.circular(4)),
                          ]);
                        }).toList(),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text('Recent activity', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              for (final booking in bookingItems.take(8))
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.receipt_long_outlined),
                    title: Text(booking.serviceName),
                    subtitle: Text('${booking.userName} | ${booking.status.label}'),
                    trailing: Text(Currency.format(booking.totalPrice)),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric(this.label, this.value, this.icon);

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(label),
                  Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
