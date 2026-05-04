import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'firestore_service.dart';
import 'fcm_service.dart';

class AuthService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  // Kayıt
  static Future<String?> register({
    required String email,
    required String password,
    required String username,
  }) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      await result.user?.updateDisplayName(username);
      await result.user?.reload();

      await FirestoreService.createUser(
        uid: result.user!.uid,
        username: username,
        email: email,
      );

      // FCM sadece mobilde
      if (!kIsWeb && result.user != null) {
        await FcmService.onUserLogin(result.user!.uid);
      }

      return result.user?.uid;
    } on FirebaseAuthException catch (e) {
      return 'Hata: ${e.message}';
    }
  }

  // Giriş
  static Future<String?> login({
    required String email,
    required String password,
  }) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      // FCM sadece mobilde
      if (!kIsWeb && result.user != null) {
        await FcmService.onUserLogin(result.user!.uid);
      }
      return result.user?.uid;
    } on FirebaseAuthException catch (e) {
      return 'Hata: ${e.message}';
    }
  }

  // Çıkış
  static Future<void> logout() async {
    final uid = _auth.currentUser?.uid;
    if (!kIsWeb && uid != null) {
      await FcmService.onUserLogout(uid);
    }
    await _auth.signOut();
  }

  // Google ile giriş
  static Future<String?> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) return 'Hata: İptal edildi';

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final UserCredential result =
          await _auth.signInWithCredential(credential);

      if (result.additionalUserInfo?.isNewUser == true) {
        final username = googleUser.email.split('@')[0];
        await FirestoreService.createUser(
          uid: result.user!.uid,
          username: username,
          email: googleUser.email,
        );
      }

      // FCM sadece mobilde
      if (!kIsWeb && result.user != null) {
        await FcmService.onUserLogin(result.user!.uid);
      }
      return result.user?.uid;
    } on FirebaseAuthException catch (e) {
      return 'Hata: ${e.message}';
    } catch (e) {
      return 'Hata: $e';
    }
  }

  static User? getCurrentUser() => _auth.currentUser;

  static Stream<User?> authStateChanges() => _auth.authStateChanges();

  static Future<String?> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
      return null;
    } on FirebaseAuthException catch (e) {
      return 'Hata: ${e.message}';
    }
  }
}