import 'package:cloud_firestore/cloud_firestore.dart';

class ServiceCategory {
  const ServiceCategory({
    required this.id,
    required this.name,
    required this.iconName,
    required this.isActive,
    this.sortOrder = 0,
  });

  final String id;
  final String name;
  final String iconName;
  final bool isActive;
  final int sortOrder;

  factory ServiceCategory.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return ServiceCategory(
      id: doc.id,
      name: data['name'] as String? ?? '',
      iconName: data['iconName'] as String? ?? 'cleaning_services',
      isActive: data['isActive'] as bool? ?? true,
      sortOrder: (data['sortOrder'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'iconName': iconName,
      'isActive': isActive,
      'sortOrder': sortOrder,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }
}
