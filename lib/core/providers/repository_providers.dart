import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../repositories/admin_repository.dart';
import '../../repositories/auth_repository.dart';
import '../../repositories/booking_repository.dart';
import '../../repositories/notification_repository.dart';
import '../../repositories/service_man_repository.dart';
import '../../repositories/service_repository.dart';
import '../../repositories/settings_repository.dart';
import '../../repositories/storage_repository.dart';
import '../../repositories/user_repository.dart';
import 'firebase_providers.dart';

final authRepositoryProvider = Provider((ref) => AuthRepository(ref.watch(firebaseAuthProvider)));
final userRepositoryProvider = Provider((ref) => UserRepository(ref.watch(firestoreProvider)));
final adminRepositoryProvider = Provider((ref) => AdminRepository(ref.watch(firestoreProvider)));
final serviceRepositoryProvider = Provider((ref) => ServiceRepository(ref.watch(firestoreProvider)));
final bookingRepositoryProvider = Provider((ref) => BookingRepository(ref.watch(firestoreProvider)));
final serviceManRepositoryProvider = Provider((ref) => ServiceManRepository(ref.watch(firestoreProvider)));
final notificationRepositoryProvider = Provider((ref) => NotificationRepository(ref.watch(firestoreProvider)));
final settingsRepositoryProvider = Provider((ref) => SettingsRepository(ref.watch(firestoreProvider)));
final storageRepositoryProvider = Provider((ref) => StorageRepository(ref.watch(firebaseStorageProvider)));
