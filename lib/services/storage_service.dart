import 'dart:typed_data';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class StorageService {
  static final FirebaseStorage _storage = FirebaseStorage.instance;
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Video yükle
  static Future<String?> uploadVideo({
    required Uint8List videoBytes,
    required String fileName,
  }) async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return null;

      final ref = _storage.ref().child('videos/$uid/$fileName');
      final uploadTask = await ref.putData(
        videoBytes,
        SettableMetadata(contentType: 'video/mp4'),
      );

      return await uploadTask.ref.getDownloadURL();
    } catch (e) {
      print('Video yükleme hatası: $e');
      return null;
    }
  }

  // Avatar yükle
  static Future<String?> uploadAvatar({
    required Uint8List imageBytes,
    String contentType = 'image/jpeg',
  }) async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return null;

      final ref = _storage.ref().child('avatars/$uid/avatar.jpg');
      final uploadTask = await ref.putData(
        imageBytes,
        SettableMetadata(contentType: contentType),
      );

      final url = await uploadTask.ref.getDownloadURL();

      // Firestore'da photoUrl güncelle
      await _db.collection('users').doc(uid).update({'photoUrl': url});

      return url;
    } catch (e) {
      print('Avatar yükleme hatası: $e');
      return null;
    }
  }

  // Flick oluştur (video + görev)
  static Future<void> createFlick({
    required String videoUrl,
    required String taskId,
    required String taskText,
    required String category,
    required String emoji,
  }) async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return;

      // Kullanıcı bilgisini al
      final userDoc = await _db.collection('users').doc(uid).get();
      final userData = userDoc.data();

      await _db.collection('flicks').add({
        'userId': uid,
        'username': userData?['username'] ?? '',
        'avatar': (userData?['username'] ?? 'U')[0].toUpperCase(),
        'taskId': taskId,
        'task': taskText,
        'category': category,
        'emoji': emoji,
        'videoUrl': videoUrl,
        'heartCount': 0,
        'fireCount': 0,
        'hahaCount': 0,
        'starCount': 0,
        'commentCount': 0,
        'shareCount': 0,
        'verified': false,
        'createdAt': FieldValue.serverTimestamp(),
      });

      // Kullanıcının flick sayısını artır
      await _db.collection('users').doc(uid).update({
        'flickCount': FieldValue.increment(1),
      });
    } catch (e) {
      print('Flick oluşturma hatası: $e');
    }
  }
}