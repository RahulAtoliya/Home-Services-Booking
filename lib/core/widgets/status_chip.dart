import 'package:flutter/material.dart';

import '../enums/booking_status.dart';

class StatusChip extends StatelessWidget {
  const StatusChip({required this.status, super.key});

  final BookingStatus status;

  @override
  Widget build(BuildContext context) {
    final colors = switch (status) {
      BookingStatus.pending => (Colors.amber.shade700, Colors.amber.shade50),
      BookingStatus.confirmed => (Colors.blue.shade700, Colors.blue.shade50),
      BookingStatus.assigned => (Colors.indigo.shade700, Colors.indigo.shade50),
      BookingStatus.onTheWay => (Colors.deepPurple.shade700, Colors.deepPurple.shade50),
      BookingStatus.workStarted => (Colors.teal.shade700, Colors.teal.shade50),
      BookingStatus.completed => (Colors.green.shade700, Colors.green.shade50),
      BookingStatus.cancelled => (Colors.red.shade700, Colors.red.shade50),
    };
    return Chip(
      label: Text(status.label),
      labelStyle: TextStyle(color: colors.$1, fontWeight: FontWeight.w700),
      backgroundColor: colors.$2,
      side: BorderSide.none,
      visualDensity: VisualDensity.compact,
    );
  }
}
