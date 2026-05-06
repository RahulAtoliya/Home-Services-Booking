import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/firestore_collections.dart';
import '../models/app_user.dart';

class UserRepository {
  const UserRepository(this._firestore);

  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _doc(String userId) {
    return _firestore.collection(FirestoreCollections.users).doc(userId);
  }

  Stream<AppUser?> watchUser(String userId) {
    return _doc(userId).snapshots().map((doc) => doc.exists ? AppUser.fromDoc(doc) : null);
  }

  Stream<List<AppUser>> watchAllUsers() {
    return _firestore
        .collection(FirestoreCollections.users)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(AppUser.fromDoc).toList());
  }

  Future<void> upsertUser(AppUser user) {
    return _doc(user.id).set(user.toMap(), SetOptions(merge: true));
  }

  Future<void> updateUser(String userId, Map<String, dynamic> data) {
    return _doc(userId).update({...data, 'updatedAt': FieldValue.serverTimestamp()});
  }

  Future<void> setActive(String userId, bool isActive) {
    return updateUser(userId, {'isActive': isActive});
  }

  Future<void> saveFcmToken(String userId, String token) {
    return _doc(userId).set({
      'fcmToken': token,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}
