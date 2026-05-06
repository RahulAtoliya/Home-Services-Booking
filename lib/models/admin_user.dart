import 'package:cloud_firestore/cloud_firestore.dart';

class AdminUser {
  const AdminUser({
    required this.id,
    required this.name,
    required this.email,
    required this.isActive,
    this.role = 'admin',
  });

  final String id;
  final String name;
  final String email;
  final String role;
  final bool isActive;

  factory AdminUser.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return AdminUser(
      id: doc.id,
      name: data['name'] as String? ?? '',
      email: data['email'] as String? ?? '',
      role: data['role'] as String? ?? 'admin',
      isActive: data['isActive'] as bool? ?? false,
    );
  }
}
