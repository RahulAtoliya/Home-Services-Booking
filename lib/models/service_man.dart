import 'package:cloud_firestore/cloud_firestore.dart';

class ServiceMan {
  const ServiceMan({
    required this.id,
    required this.name,
    required this.mobile,
    required this.skills,
    required this.isAvailable,
    required this.isActive,
    this.assignedJobs = const [],
  });

  final String id;
  final String name;
  final String mobile;
  final List<String> skills;
  final bool isAvailable;
  final bool isActive;
  final List<String> assignedJobs;

  factory ServiceMan.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return ServiceMan(
      id: doc.id,
      name: data['name'] as String? ?? '',
      mobile: data['mobile'] as String? ?? '',
      skills: List<String>.from(data['skills'] as List? ?? const []),
      isAvailable: data['isAvailable'] as bool? ?? true,
      isActive: data['isActive'] as bool? ?? true,
      assignedJobs: List<String>.from(data['assignedJobs'] as List? ?? const []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'mobile': mobile,
      'skills': skills,
      'isAvailable': isAvailable,
      'isActive': isActive,
      'assignedJobs': assignedJobs,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }
}
