import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/firestore_collections.dart';
import '../models/service.dart';
import '../models/service_category.dart';

class ServiceRepository {
  const ServiceRepository(this._firestore);

  final FirebaseFirestore _firestore;

  Stream<List<ServiceCategory>> watchCategories({bool activeOnly = true}) {
    Query<Map<String, dynamic>> query = _firestore
        .collection(FirestoreCollections.categories)
        .orderBy('sortOrder')
        .orderBy('name');
    if (activeOnly) query = query.where('isActive', isEqualTo: true);
    return query.snapshots().map((snap) => snap.docs.map(ServiceCategory.fromDoc).toList());
  }

  Stream<List<Service>> watchServices({bool activeOnly = true, String? categoryId}) {
    Query<Map<String, dynamic>> query = _firestore.collection(FirestoreCollections.services);
    if (activeOnly) query = query.where('isActive', isEqualTo: true);
    if (categoryId != null && categoryId.isNotEmpty) {
      query = query.where('categoryId', isEqualTo: categoryId);
    }
    return query.orderBy('name').snapshots().map((snap) => snap.docs.map(Service.fromDoc).toList());
  }

  Stream<List<Service>> watchPopularServices() {
    return _firestore
        .collection(FirestoreCollections.services)
        .where('isActive', isEqualTo: true)
        .where('isPopular', isEqualTo: true)
        .orderBy('name')
        .snapshots()
        .map((snap) => snap.docs.map(Service.fromDoc).toList());
  }

  Stream<Service?> watchService(String id) {
    return _firestore
        .collection(FirestoreCollections.services)
        .doc(id)
        .snapshots()
        .map((doc) => doc.exists ? Service.fromDoc(doc) : null);
  }

  Future<String> saveService(Service service) async {
    final doc = service.id.isEmpty
        ? _firestore.collection(FirestoreCollections.services).doc()
        : _firestore.collection(FirestoreCollections.services).doc(service.id);
    await doc.set(service.toMap(), SetOptions(merge: true));
    return doc.id;
  }

  Future<void> deleteService(String serviceId) {
    return _firestore.collection(FirestoreCollections.services).doc(serviceId).delete();
  }

  Future<void> saveCategory(ServiceCategory category) {
    final doc = category.id.isEmpty
        ? _firestore.collection(FirestoreCollections.categories).doc()
        : _firestore.collection(FirestoreCollections.categories).doc(category.id);
    return doc.set(category.toMap(), SetOptions(merge: true));
  }
}
