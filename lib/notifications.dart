import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class OrderNotifier {
  OrderNotifier._();

  static final plugin = FlutterLocalNotificationsPlugin();
  static bool _ready = false;

  static Future<void> ensureReady() async {
    if (_ready) return;
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    await plugin.initialize(const InitializationSettings(android: android, iOS: ios));
    await plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.requestNotificationsPermission();
    await plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
    _ready = true;
  }

  static Future<void> show({required int id, required String title, required String body}) async {
    try {
      await ensureReady();
      await plugin.show(
        id,
        title,
        body,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'orders',
            'Shop orders',
            channelDescription: 'New website and app orders',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
        ),
      );
    } catch (_) {}
  }
}
