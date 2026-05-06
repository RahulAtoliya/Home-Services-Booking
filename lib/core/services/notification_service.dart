import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

class NotificationService {
  NotificationService._();

  static final instance = NotificationService._();
  final _messaging = FirebaseMessaging.instance;

  Future<void> bootstrap() async {
    if (kIsWeb) return;
    await _messaging.requestPermission(alert: true, badge: true, sound: true);
    await _messaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );
    await _messaging.subscribeToTopic('all');
  }

  Future<String?> fcmToken() => _messaging.getToken();

  Stream<String> get tokenRefreshes => _messaging.onTokenRefresh;
}
