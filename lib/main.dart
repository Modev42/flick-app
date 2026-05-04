import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'firebase_options.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/app_colors.dart';
import 'screens/auth/login_screen.dart';
import 'screens/splash/splash_screen.dart';
import 'widgets/main_navigation.dart';
import 'screens/onboarding_screen.dart';

// FCM sadece mobilde import edilir
import 'services/fcm_service.dart' if (dart.library.html) 'services/fcm_service_stub.dart';
import 'services/notification_service.dart';

void main() {
  runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();

    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    if (!kIsWeb) {
      try {
        await NotificationService.initialize();
        await FcmService.initialize();
      } catch (e) {
        debugPrint('FCM init hatası: $e');
      }

      try {
        await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
      } catch (e) {
        debugPrint('Orientation ayar hatası: $e');
      }

      try {
        SystemChrome.setSystemUIOverlayStyle(
          const SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: Brightness.light,
          ),
        );
      } catch (e) {
        debugPrint('SystemUI style hatası: $e');
      }
    }

    runApp(const ProviderScope(child: FlickApp()));
  }, (error, stackTrace) {
    debugPrint('Unhandled app error: $error\n$stackTrace');
  });
}

class FlickApp extends StatelessWidget {
  const FlickApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flick',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const AuthWrapper(),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<SharedPreferences>(
      future: SharedPreferences.getInstance(),
      builder: (context, prefsSnapshot) {
        if (!prefsSnapshot.hasData) {
          return const Scaffold(
            backgroundColor: AppColors.background,
            body: Center(child: CircularProgressIndicator(color: AppColors.primary)),
          );
        }

        final onboardingDone = prefsSnapshot.data!.getBool('onboarding_done') ?? false;

        if (!onboardingDone) {
          return const OnboardingScreen();
        }

        return StreamBuilder<User?>(
          stream: FirebaseAuth.instance.authStateChanges(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const SplashScreen();
            }
            if (snapshot.hasData && snapshot.data != null) {
              return const MainNavigation();
            }
            return const LoginScreen();
          },
        );
      },
    );
  }
}