import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/enums/pricing_type.dart';

class Service {
  const Service({
    required this.id,
    required this.categoryId,
    required this.name,
    required this.description,
    required this.pricingType,
    required this.flatPrice,
    required this.pricePerSqFt,
    required this.durationMinutes,
    required this.isActive,
    this.imageUrl = '',
    this.terms = '',
    this.isPopular = false,
  });

  final String id;
  final String categoryId;
  final String name;
  final String description;
  final PricingType pricingType;
  final double flatPrice;
  final double pricePerSqFt;
  final int durationMinutes;
  final bool isActive;
  final String imageUrl;
  final String terms;
  final bool isPopular;

  factory Service.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return Service(
      id: doc.id,
      categoryId: data['categoryId'] as String? ?? '',
      name: data['name'] as String? ?? '',
      description: data['description'] as String? ?? '',
      pricingType: PricingType.fromValue(data['pricingType'] as String? ?? 'flat'),
      flatPrice: (data['flatPrice'] as num?)?.toDouble() ?? 0,
      pricePerSqFt: (data['pricePerSqFt'] as num?)?.toDouble() ?? 0,
      durationMinutes: (data['durationMinutes'] as num?)?.toInt() ?? 60,
      isActive: data['isActive'] as bool? ?? true,
      imageUrl: data['imageUrl'] as String? ?? '',
      terms: data['terms'] as String? ?? '',
      isPopular: data['isPopular'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'categoryId': categoryId,
      'name': name,
      'description': description,
      'pricingType': pricingType.value,
      'flatPrice': flatPrice,
      'pricePerSqFt': pricePerSqFt,
      'durationMinutes': durationMinutes,
      'isActive': isActive,
      'imageUrl': imageUrl,
      'terms': terms,
      'isPopular': isPopular,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  double calculateTotal(double? areaSize) {
    if (pricingType == PricingType.flat) return flatPrice;
    return (areaSize ?? 0) * pricePerSqFt;
  }
}
