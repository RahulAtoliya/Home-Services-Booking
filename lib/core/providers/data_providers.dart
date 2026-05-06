import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/app_settings.dart';
import '../../models/app_user.dart';
import '../../models/booking.dart';
import '../../models/service.dart';
import '../../models/service_category.dart';
import '../../models/service_man.dart';
import '../enums/booking_status.dart';
import 'firebase_providers.dart';
import 'repository_providers.dart';

final currentUserProfileProvider = StreamProvider<AppUser?>((ref) {
  final auth = ref.watch(authStateProvider).valueOrNull;
  if (auth == null) return const Stream.empty();
  return ref.watch(userRepositoryProvider).watchUser(auth.uid);
});

final categoriesProvider = StreamProvider<List<ServiceCategory>>((ref) {
  return ref.watch(serviceRepositoryProvider).watchCategories();
});

final allCategoriesProvider = StreamProvider<List<ServiceCategory>>((ref) {
  return ref.watch(serviceRepositoryProvider).watchCategories(activeOnly: false);
});

final servicesProvider = StreamProvider<List<Service>>((ref) {
  return ref.watch(serviceRepositoryProvider).watchServices();
});

final allServicesProvider = StreamProvider<List<Service>>((ref) {
  return ref.watch(serviceRepositoryProvider).watchServices(activeOnly: false);
});

final popularServicesProvider = StreamProvider<List<Service>>((ref) {
  return ref.watch(serviceRepositoryProvider).watchPopularServices();
});

final serviceByIdProvider = StreamProvider.family<Service?, String>((ref, id) {
  return ref.watch(serviceRepositoryProvider).watchService(id);
});

final userBookingsProvider = StreamProvider<List<Booking>>((ref) {
  final auth = ref.watch(authStateProvider).valueOrNull;
  if (auth == null) return const Stream.empty();
  return ref.watch(bookingRepositoryProvider).watchUserBookings(auth.uid);
});

final adminBookingsProvider = StreamProvider.family<List<Booking>, BookingStatus?>((ref, status) {
  return ref.watch(bookingRepositoryProvider).watchAllBookings(status: status);
});

final adminUsersProvider = StreamProvider<List<AppUser>>((ref) {
  return ref.watch(userRepositoryProvider).watchAllUsers();
});

final serviceMenProvider = StreamProvider<List<ServiceMan>>((ref) {
  return ref.watch(serviceManRepositoryProvider).watchServiceMen();
});

final appSettingsProvider = StreamProvider<AppSettings>((ref) {
  return ref.watch(settingsRepositoryProvider).watchSettings();
});
