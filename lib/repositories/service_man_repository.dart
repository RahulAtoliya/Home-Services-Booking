import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/firestore_collections.dart';
import '../models/service_man.dart';

class ServiceManRepository {
  const ServiceManRepository(this._firestore);

  final FirebaseFirestore _firestore;

  Stream<List<ServiceMan>> watchServiceMen({bool activeOnly = false}) {
    Query<Map<String, dynamic>> query = _firestore.collection(FirestoreCollections.serviceMen);
    if (activeOnly) query = query.where('isActive', isEqualTo: true);
    return query.orderBy('name').snapshots().map((snap) => snap.docs.map(ServiceMan.fromDoc).toList());
  }

  Future<String> save(ServiceMan man) async {
    final doc = man.id.isEmpty
        ? _firestore.collection(FirestoreCollections.serviceMen).doc()
        : _firestore.collection(FirestoreCollections.serviceMen).doc(man.id);
    await doc.set(man.toMap(), SetOptions(merge: true));
    return doc.id;
  }

  Future<void> delete(String id) {
    return _firestore.collection(FirestoreCollections.serviceMen).doc(id).delete();
  }
}
