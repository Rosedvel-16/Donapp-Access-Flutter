import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  Future<void> init() async {
    if (kIsWeb) return;

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const init = InitializationSettings(android: android);
    await _plugin.initialize(init);

    const channel = AndroidNotificationChannel(
      'donapp_ofertas',
      'Ofertas Donapp',
      description: 'Alertas de ofertas y vencimientos',
      importance: Importance.high,
    );
    await _plugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);

    _ready = true;
  }

  Future<void> show({
    required String title,
    required String body,
    bool playSound = true,
  }) async {
    if (!_ready || kIsWeb) return;

    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        'donapp_ofertas',
        'Ofertas Donapp',
        importance: Importance.high,
        priority: Priority.high,
        playSound: playSound,
      ),
    );
    await _plugin.show(
      DateTime.now().millisecondsSinceEpoch % 100000,
      title,
      body,
      details,
    );
  }
}
