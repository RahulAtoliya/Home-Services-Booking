import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/firestore_collections.dart';
import '../models/app_settings.dart';

class SettingsRepository {
  const SettingsRepository(this._firestore);

  final FirebaseFirestore _firestore;

  Stream<AppSettings> watchSettings() {
    return _firestore
        .collection(FirestoreCollections.settings)
        .doc('global')
        .snapshots()
        .map((doc) => doc.exists ? AppSettings.fromDoc(doc) : const AppSettings());
  }

  Future<void> save(AppSettings settings) {
    return _firestore
        .collection(FirestoreCollections.settings)
        .doc('global')
        .set(settings.toMap(), SetOptions(merge: true));
  }
}
