import 'package:flutter/foundation.dart' show kIsWeb, debugPrint;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'firestore_service.dart';
import 'notification_service.dart';

/// Firebase Cloud Messaging token yönetimi ve mesaj dinleme.
class FcmService {
  FcmService._();

  static final FirebaseMessaging _fcm = FirebaseMessaging.instance;

  /// Uygulamanın ilk açılışında çağrılır. İzin ister, token kaydeder, dinleyicileri kurar.
  static Future<void> initialize() async {
    if (kIsWeb) return;

    // 0. Arka plan mesaj işleyicisini kaydet
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    // 1. İzin iste
    final settings = await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
      announcement: false,
      carPlay: false,
      criticalAlert: false,
    );

    debugPrint('FCM İzin: ${settings.authorizationStatus}');

    if (settings.authorizationStatus == AuthorizationStatus.denied) {
      debugPrint('Kullanıcı FCM iznini reddetti.');
      return;
    }

    // 2. Token'ı al ve Firestore'a kaydet
    await _refreshAndSaveToken();

    // 3. Token yenilenince tekrar kaydet
    _fcm.onTokenRefresh.listen((newToken) async {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid != null) {
        await FirestoreService.saveFcmToken(uid: uid, token: newToken);
      }
    });

    // 4. Uygulama AÇIKKEN gelen mesajları göster
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint('Foreground mesaj: ${message.notification?.title}');
      NotificationService.showFromRemoteMessage(message);
    });

    // 5. Uygulama ARKADA İKEN bildirime tıklandığında
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      debugPrint('Arka plan bildirime tıklandı: ${message.data}');
    });

    // 6. Uygulama KAPALI İKEN tıklanmış bildirimi yakala
    final initialMessage = await _fcm.getInitialMessage();
    if (initialMessage != null) {
      debugPrint('Kapalıyken tıklanmış bildirim: ${initialMessage.data}');
    }
  }

  /// Token'ı al ve giriş yapmış kullanıcı varsa Firestore'a kaydet.
  static Future<void> _refreshAndSaveToken() async {
    if (kIsWeb) return;
    try {
      final token = await _fcm.getToken();
      if (token == null) return;
      debugPrint('FCM Token: $token');
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid != null) {
        await FirestoreService.saveFcmToken(uid: uid, token: token);
      }
    } catch (e) {
      debugPrint('FCM token alma hatası: $e');
    }
  }

  /// Oturum açtıktan sonra çağrılır — token'ı yeni kullanıcıya bağla.
  static Future<void> onUserLogin(String uid) async {
    if (kIsWeb) return;
    try {
      final token = await _fcm.getToken();
      if (token != null) {
        await FirestoreService.saveFcmToken(uid: uid, token: token);
      }
    } catch (e) {
      debugPrint('Login sonrası FCM kayıt hatası: $e');
    }
  }

  /// Çıkış yaparken token'ı kaldır.
  static Future<void> onUserLogout(String uid) async {
    if (kIsWeb) return;
    try {
      final token = await _fcm.getToken();
      if (token != null) {
        await FirestoreService.removeFcmToken(uid: uid, token: token);
      }
      await _fcm.deleteToken();
    } catch (e) {
      debugPrint('Logout FCM hatası: $e');
    }
  }
}

/// Uygulama tamamen kapalıyken FCM mesajlarını işler.
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  debugPrint('Background FCM mesajı: ${message.notification?.title}');
}
