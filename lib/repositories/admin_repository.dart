import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/firestore_collections.dart';
import '../models/admin_user.dart';

class AdminRepository {
  const AdminRepository(this._firestore);

  final FirebaseFirestore _firestore;

  Stream<AdminUser?> watchAdmin(String uid) {
    return _firestore
        .collection(FirestoreCollections.admins)
        .doc(uid)
        .snapshots()
        .map((doc) => doc.exists ? AdminUser.fromDoc(doc) : null);
  }

  Future<bool> isActiveAdmin(String uid) async {
    final doc = await _firestore.collection(FirestoreCollections.admins).doc(uid).get();
    if (!doc.exists) return false;
    return AdminUser.fromDoc(doc).isActive;
  }
}
