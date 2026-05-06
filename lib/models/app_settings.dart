import 'package:cloud_firestore/cloud_firestore.dart';

class AppSettings {
  const AppSettings({
    this.currency = 'INR',
    this.taxPercent = 0,
    this.serviceRadiusKm = 12,
    this.timeSlots = const ['09:00 AM', '11:00 AM', '02:00 PM', '04:00 PM'],
    this.cancellationRules = 'Cancellation is allowed before confirmation.',
  });

  final String currency;
  final double taxPercent;
  final double serviceRadiusKm;
  final List<String> timeSlots;
  final String cancellationRules;

  factory AppSettings.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return AppSettings(
      currency: data['currency'] as String? ?? 'INR',
      taxPercent: (data['taxPercent'] as num?)?.toDouble() ?? 0,
      serviceRadiusKm: (data['serviceRadiusKm'] as num?)?.toDouble() ?? 12,
      timeSlots: List<String>.from(data['timeSlots'] as List? ?? const []),
      cancellationRules: data['cancellationRules'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'currency': currency,
      'taxPercent': taxPercent,
      'serviceRadiusKm': serviceRadiusKm,
      'timeSlots': timeSlots,
      'cancellationRules': cancellationRules,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }
}
