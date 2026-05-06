import 'package:cloud_firestore/cloud_firestore.dart';

class AppUser {
  const AppUser({
    required this.id,
    required this.fullName,
    required this.mobile,
    required this.email,
    required this.isActive,
    this.address = '',
    this.latitude,
    this.longitude,
    this.googleMapsUrl = '',
    this.profileImageUrl = '',
    this.fcmToken = '',
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String fullName;
  final String mobile;
  final String email;
  final String address;
  final double? latitude;
  final double? longitude;
  final String googleMapsUrl;
  final String profileImageUrl;
  final String fcmToken;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory AppUser.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return AppUser(
      id: doc.id,
      fullName: data['fullName'] as String? ?? '',
      mobile: data['mobile'] as String? ?? '',
      email: data['email'] as String? ?? '',
      address: data['address'] as String? ?? '',
      latitude: (data['latitude'] as num?)?.toDouble(),
      longitude: (data['longitude'] as num?)?.toDouble(),
      googleMapsUrl: data['googleMapsUrl'] as String? ?? '',
      profileImageUrl: data['profileImageUrl'] as String? ?? '',
      fcmToken: data['fcmToken'] as String? ?? '',
      isActive: data['isActive'] as bool? ?? true,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'fullName': fullName,
      'mobile': mobile,
      'email': email,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'googleMapsUrl': googleMapsUrl,
      'profileImageUrl': profileImageUrl,
      'fcmToken': fcmToken,
      'isActive': isActive,
      'createdAt': createdAt == null ? FieldValue.serverTimestamp() : Timestamp.fromDate(createdAt!),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  AppUser copyWith({
    String? fullName,
    String? mobile,
    String? email,
    String? address,
    double? latitude,
    double? longitude,
    String? googleMapsUrl,
    String? profileImageUrl,
    String? fcmToken,
    bool? isActive,
  }) {
    return AppUser(
      id: id,
      fullName: fullName ?? this.fullName,
      mobile: mobile ?? this.mobile,
      email: email ?? this.email,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      googleMapsUrl: googleMapsUrl ?? this.googleMapsUrl,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      fcmToken: fcmToken ?? this.fcmToken,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
