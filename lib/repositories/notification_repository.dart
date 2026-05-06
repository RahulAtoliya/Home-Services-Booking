import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/firestore_collections.dart';
import '../models/app_notification.dart';

class NotificationRepository {
  const NotificationRepository(this._firestore);

  final FirebaseFirestore _firestore;

  Stream<List<AppNotification>> watchUserNotifications(String userId) {
    return _firestore
        .collection(FirestoreCollections.notifications)
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(AppNotification.fromDoc).toList());
  }

  Future<void> create(AppNotification notification) {
    return _firestore.collection(FirestoreCollections.notifications).add(notification.toMap());
  }

  Future<void> broadcast(String title, String body) {
    return create(AppNotification(id: '', title: title, body: body, topic: 'all', createdAt: DateTime.now()));
  }
}
