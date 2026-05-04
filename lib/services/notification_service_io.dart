import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

/// Yerel bildirim kanalı ve gösterimi yönetir.
class NotificationService {
  NotificationService._();

  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  // Android bildirim kanalı
  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'flick_high_importance', // id
    'Flick Bildirimleri', // name
    description: 'Flick uygulamasından gelen anlık bildirimler',
    importance: Importance.high,
    playSound: true,
    enableVibration: true,
    showBadge: true,
  );

  /// Uygulamanın ilk açılışında çağrılır (main.dart'tan).
  static Future<void> initialize() async {
    // Android ayarları — varsayılan uygulama ikonunu kullan
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    // iOS ayarları
    const DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _plugin.initialize(
      settings,
      onDidReceiveNotificationResponse: _onNotifTapped,
    );

    // Yüksek öncelikli kanalı oluştur (Android 8+)
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_channel);
  }

  /// Bildirime tıklandığında çalışır.
  static void _onNotifTapped(NotificationResponse response) {
    // İleride deep-link yönlendirme buraya eklenecek
    debugPrint('Bildirime tıklandı: ${response.payload}');
  }

  /// FCM mesajından yerel bildirim göster (foreground).
  static Future<void> showFromRemoteMessage(RemoteMessage message) async {
    final notification = message.notification;
    if (notification == null) return;

    final String type = message.data['type'] ?? 'general';

    await _plugin.show(
      notification.hashCode,
      notification.title ?? 'Flick',
      notification.body ?? '',
      NotificationDetails(
        android: AndroidNotificationDetails(
          _channel.id,
          _channel.name,
          channelDescription: _channel.description,
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
          color: const Color(0xFF6C63FF),
          largeIcon: const DrawableResourceAndroidBitmap('@mipmap/ic_launcher'),
          styleInformation: BigTextStyleInformation(
            notification.body ?? '',
            contentTitle: notification.title,
          ),
          // Bildirim tipine göre gruplama
          groupKey: 'flick_$type',
          setAsGroupSummary: false,
          ticker: notification.title,
          playSound: true,
          enableVibration: true,
          enableLights: true,
          ledColor: const Color(0xFF6C63FF),
          ledOnMs: 1000,
          ledOffMs: 500,
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      payload: type,
    );
  }

  /// Rozet/badge sayısını sıfırla (iOS)
  static Future<void> clearBadge() async {
    await _plugin
        .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(alert: true, badge: true, sound: true);
  }
}
