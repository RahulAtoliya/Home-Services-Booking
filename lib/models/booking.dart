import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/enums/booking_status.dart';
import '../core/enums/pricing_type.dart';

class Booking {
  const Booking({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userMobile,
    required this.serviceId,
    required this.serviceName,
    required this.pricingType,
    required this.flatPrice,
    required this.pricePerSqFt,
    required this.totalPrice,
    required this.bookingDate,
    required this.bookingTime,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.googleMapsUrl,
    required this.status,
    this.areaSize,
    this.assignedServiceManId = '',
    this.specialInstructions = '',
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String userId;
  final String userName;
  final String userMobile;
  final String serviceId;
  final String serviceName;
  final PricingType pricingType;
  final double flatPrice;
  final double pricePerSqFt;
  final double? areaSize;
  final double totalPrice;
  final DateTime bookingDate;
  final String bookingTime;
  final String address;
  final double latitude;
  final double longitude;
  final String googleMapsUrl;
  final BookingStatus status;
  final String assignedServiceManId;
  final String specialInstructions;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory Booking.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return Booking(
      id: doc.id,
      userId: data['userId'] as String? ?? '',
      userName: data['userName'] as String? ?? '',
      userMobile: data['userMobile'] as String? ?? '',
      serviceId: data['serviceId'] as String? ?? '',
      serviceName: data['serviceName'] as String? ?? '',
      pricingType: PricingType.fromValue(data['pricingType'] as String? ?? 'flat'),
      flatPrice: (data['flatPrice'] as num?)?.toDouble() ?? 0,
      pricePerSqFt: (data['pricePerSqFt'] as num?)?.toDouble() ?? 0,
      areaSize: (data['areaSize'] as num?)?.toDouble(),
      totalPrice: (data['totalPrice'] as num?)?.toDouble() ?? 0,
      bookingDate: (data['bookingDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      bookingTime: data['bookingTime'] as String? ?? '',
      address: data['address'] as String? ?? '',
      latitude: (data['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (data['longitude'] as num?)?.toDouble() ?? 0,
      googleMapsUrl: data['googleMapsUrl'] as String? ?? '',
      status: BookingStatus.fromValue(data['status'] as String? ?? 'pending'),
      assignedServiceManId: data['assignedServiceManId'] as String? ?? '',
      specialInstructions: data['specialInstructions'] as String? ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'bookingId': id,
      'userId': userId,
      'userName': userName,
      'userMobile': userMobile,
      'serviceId': serviceId,
      'serviceName': serviceName,
      'pricingType': pricingType.value,
      'flatPrice': flatPrice,
      'pricePerSqFt': pricePerSqFt,
      'areaSize': areaSize,
      'totalPrice': totalPrice,
      'bookingDate': Timestamp.fromDate(bookingDate),
      'bookingTime': bookingTime,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'googleMapsUrl': googleMapsUrl,
      'status': status.value,
      'assignedServiceManId': assignedServiceManId,
      'specialInstructions': specialInstructions,
      'createdAt': createdAt == null ? FieldValue.serverTimestamp() : Timestamp.fromDate(createdAt!),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }
}
