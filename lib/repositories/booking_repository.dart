import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/firestore_collections.dart';
import '../core/enums/booking_status.dart';
import '../models/booking.dart';

class BookingRepository {
  const BookingRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _bookings {
    return _firestore.collection(FirestoreCollections.bookings);
  }

  Stream<List<Booking>> watchUserBookings(String userId) {
    return _bookings
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(Booking.fromDoc).toList());
  }

  Stream<List<Booking>> watchAllBookings({BookingStatus? status}) {
    Query<Map<String, dynamic>> query = _bookings;
    if (status != null) query = query.where('status', isEqualTo: status.value);
    return query
        .orderBy('bookingDate', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(Booking.fromDoc).toList());
  }

  Future<String> createBooking(Booking booking) async {
    final doc = _bookings.doc();
    await doc.set(Booking(id: doc.id, userId: booking.userId, userName: booking.userName, userMobile: booking.userMobile, serviceId: booking.serviceId, serviceName: booking.serviceName, pricingType: booking.pricingType, flatPrice: booking.flatPrice, pricePerSqFt: booking.pricePerSqFt, totalPrice: booking.totalPrice, bookingDate: booking.bookingDate, bookingTime: booking.bookingTime, address: booking.address, latitude: booking.latitude, longitude: booking.longitude, googleMapsUrl: booking.googleMapsUrl, status: BookingStatus.pending, areaSize: booking.areaSize, specialInstructions: booking.specialInstructions).toMap());
    await _firestore.collection(FirestoreCollections.notifications).add({
      'userId': booking.userId,
      'title': 'Booking created',
      'body': '${booking.serviceName} is pending confirmation.',
      'bookingId': doc.id,
      'isRead': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
    return doc.id;
  }

  Future<void> updateStatus(String bookingId, BookingStatus status) async {
    await _bookings.doc(bookingId).update({
      'status': status.value,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> assignServiceMan(String bookingId, String serviceManId) async {
    final batch = _firestore.batch();
    batch.update(_bookings.doc(bookingId), {
      'assignedServiceManId': serviceManId,
      'status': BookingStatus.assigned.value,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    batch.update(_firestore.collection(FirestoreCollections.serviceMen).doc(serviceManId), {
      'assignedJobs': FieldValue.arrayUnion([bookingId]),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    await batch.commit();
  }
}
