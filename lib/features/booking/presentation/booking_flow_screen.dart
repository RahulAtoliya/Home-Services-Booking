import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/enums/booking_status.dart';
import '../../../core/enums/pricing_type.dart';
import '../../../core/providers/data_providers.dart';
import '../../../core/providers/repository_providers.dart';
import '../../../core/services/location_service.dart';
import '../../../core/utils/currency.dart';
import '../../../core/utils/maps.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../models/booking.dart';

class BookingFlowScreen extends ConsumerStatefulWidget {
  const BookingFlowScreen({required this.serviceId, super.key});

  final String serviceId;

  @override
  ConsumerState<BookingFlowScreen> createState() => _BookingFlowScreenState();
}

class _BookingFlowScreenState extends ConsumerState<BookingFlowScreen> {
  final _formKey = GlobalKey<FormState>();
  final _area = TextEditingController();
  final _address = TextEditingController();
  final _instructions = TextEditingController();
  DateTime _date = DateTime.now().add(const Duration(days: 1));
  String _time = '09:00 AM';
  double? _lat;
  double? _lng;
  bool _loading = false;

  @override
  void dispose() {
    _area.dispose();
    _address.dispose();
    _instructions.dispose();
    super.dispose();
  }

  Future<void> _useGps() async {
    final location = await LocationService().currentLocation();
    setState(() {
      _lat = location.latitude;
      _lng = location.longitude;
      _address.text = location.googleMapsUrl;
    });
  }

  @override
  Widget build(BuildContext context) {
    final service = ref.watch(serviceByIdProvider(widget.serviceId));
    final profile = ref.watch(currentUserProfileProvider).valueOrNull;
    if (profile != null && _address.text.isEmpty) {
      _address.text = profile.address;
      _lat ??= profile.latitude;
      _lng ??= profile.longitude;
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Confirm booking')),
      body: AsyncValueView(
        value: service,
        data: (item) {
          if (item == null) return const Center(child: Text('Service not found.'));
          final area = double.tryParse(_area.text);
          final total = item.calculateTotal(area);
          final needsArea = item.pricingType == PricingType.area;
          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(item.name, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900)),
                const SizedBox(height: 16),
                if (needsArea)
                  TextFormField(
                    controller: _area,
                    validator: (value) => Validators.positiveNumber(value, 'Area size'),
                    keyboardType: TextInputType.number,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(labelText: 'Floor area size', suffixText: 'sq.ft'),
                  ),
                if (needsArea) const SizedBox(height: 14),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.calendar_today_outlined),
                  title: Text('${_date.day}/${_date.month}/${_date.year}'),
                  trailing: const Icon(Icons.edit_calendar_outlined),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 60)),
                      initialDate: _date,
                    );
                    if (picked != null) setState(() => _date = picked);
                  },
                ),
                DropdownButtonFormField<String>(
                  value: _time,
                  decoration: const InputDecoration(labelText: 'Time slot'),
                  items: const ['09:00 AM', '11:00 AM', '02:00 PM', '04:00 PM', '06:00 PM']
                      .map((slot) => DropdownMenuItem(value: slot, child: Text(slot)))
                      .toList(),
                  onChanged: (value) => setState(() => _time = value ?? _time),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _address,
                  validator: (value) => Validators.required(value, 'Address'),
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Service address'),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(onPressed: _useGps, icon: const Icon(Icons.my_location), label: const Text('Use GPS current location')),
                const SizedBox(height: 14),
                TextFormField(controller: _instructions, maxLines: 3, decoration: const InputDecoration(labelText: 'Special instructions')),
                const SizedBox(height: 18),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Price summary', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                        const SizedBox(height: 8),
                        Text(
                          needsArea
                              ? '${area ?? 0} sq.ft x ${Currency.format(item.pricePerSqFt)} = ${Currency.format(total)}'
                              : 'Flat service price = ${Currency.format(total)}',
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: _loading || profile == null
                      ? null
                      : () async {
                          if (!_formKey.currentState!.validate()) return;
                          setState(() => _loading = true);
                          try {
                            final lat = _lat ?? 0;
                            final lng = _lng ?? 0;
                            await ref.read(bookingRepositoryProvider).createBooking(
                                  Booking(
                                    id: '',
                                    userId: profile.id,
                                    userName: profile.fullName,
                                    userMobile: profile.mobile,
                                    serviceId: item.id,
                                    serviceName: item.name,
                                    pricingType: item.pricingType,
                                    flatPrice: item.flatPrice,
                                    pricePerSqFt: item.pricePerSqFt,
                                    areaSize: needsArea ? area : null,
                                    totalPrice: total,
                                    bookingDate: _date,
                                    bookingTime: _time,
                                    address: _address.text.trim(),
                                    latitude: lat,
                                    longitude: lng,
                                    googleMapsUrl: MapsUrl.fromLatLng(lat, lng),
                                    status: BookingStatus.pending,
                                    specialInstructions: _instructions.text.trim(),
                                  ),
                                );
                            if (mounted) context.go('/bookings');
                          } finally {
                            if (mounted) setState(() => _loading = false);
                          }
                        },
                  icon: const Icon(Icons.check_circle_outline),
                  label: Text(_loading ? 'Booking...' : 'Confirm booking'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
