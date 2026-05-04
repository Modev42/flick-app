import 'package:cloud_firestore/cloud_firestore.dart';
import 'badge_service.dart';

class FirestoreService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Kullanıcı oluştur
  static Future<void> createUser({
    required String uid,
    required String username,
    required String email,
  }) async {
    try {
      await _db.collection('users').doc(uid).set({
        'uid': uid,
        'username': username,
        'email': email,
        'displayName': username,
        'photoUrl': '',
        'bio': '',
        'flickLink': 'flick.app/$username',
        'followerCount': 0,
        'followingCount': 0,
        'flickCount': 0,
        'totalVotes': 0,
        'badges': [],
        'points': 0,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Kullanıcı oluşturma hatası: $e');
    }
  }
  // FCM Token kaydet
  static Future<void> saveFcmToken({
    required String uid,
    required String token,
  }) async {
    try {
      await _db.collection('users').doc(uid).collection('fcm_tokens').doc(token).set({
        'token': token,
        'updatedAt': FieldValue.serverTimestamp(),
        'platform': 'android', // TODO: platform detect
      });
    } catch (e) {
      print('FCM token kaydetme hatası: $e');
    }
  }

  // FCM Token kaldır (logout)
  static Future<void> removeFcmToken({
    required String uid,
    required String token,
  }) async {
    try {
      await _db.collection('users').doc(uid).collection('fcm_tokens').doc(token).delete();
    } catch (e) {
      print('FCM token kaldırma hatası: $e');
    }
  }

  static Future<Map<String, dynamic>?> getUser(String uid) async {
    try {
      DocumentSnapshot doc = await _db.collection('users').doc(uid).get();
      if (doc.exists) {
        return doc.data() as Map<String, dynamic>;
      }
      return null;
    } catch (e) {
      print('Kullanıcı getirme hatası: $e');
      return null;
    }
  }

  // Görev listesi getir
  static Future<List<Map<String, dynamic>>> getTasks() async {
    try {
      QuerySnapshot snapshot = await _db
          .collection('tasks')
          .where('isActive', isEqualTo: true)
          .get();
      return snapshot.docs
          .map((doc) => {'id': doc.id, ...doc.data() as Map<String, dynamic>})
          .toList();
    } catch (e) {
      print('Görev getirme hatası: $e');
      return [];
    }
  }

  // Feed getir
  static Future<List<Map<String, dynamic>>> getFeed() async {
    try {
      QuerySnapshot snapshot = await _db
          .collection('flicks')
          .orderBy('createdAt', descending: true)
          .limit(20)
          .get();
      return snapshot.docs
          .map((doc) => {'id': doc.id, ...doc.data() as Map<String, dynamic>})
          .toList();
    } catch (e) {
      print('Feed getirme hatası: $e');
      return [];
    }
  }

  // Beğeni güncelle
  static Future<void> updateLike({
    required String flickId,
    required String field,
    required bool isLiked,
  }) async {
    try {
      await _db.collection('flicks').doc(flickId).update({
        field: FieldValue.increment(isLiked ? 1 : -1),
      });
    } catch (e) {
      print('Beğeni hatası: $e');
    }
  }

  // Bildirim gönder
static Future<void> sendNotification({
  required String toUserId,
  required String fromUserId,
  required String type,
  required String message,
}) async {
  try {
    await _db
        .collection('notifications')
        .doc(toUserId)
        .collection('items')
        .add({
      'type': type,
      'fromUserId': fromUserId,
      'message': message,
      'isRead': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
  } catch (e) {
    print('Bildirim hatası: $e');
  }
}

// Bildirimleri getir
static Stream<List<Map<String, dynamic>>> getNotifications(String userId) {
  return _db
      .collection('notifications')
      .doc(userId)
      .collection('items')
      .orderBy('createdAt', descending: true)
      .limit(20)
      .snapshots()
      .map((snapshot) => snapshot.docs
          .map((doc) => {'id': doc.id, ...doc.data()})
          .toList());
}

// Bildirimi okundu yap
static Future<void> markNotificationRead({
  required String userId,
  required String notifId,
}) async {
  await _db
      .collection('notifications')
      .doc(userId)
      .collection('items')
      .doc(notifId)
      .update({'isRead': true});
}

// Tüm bildirimleri okundu yap
static Future<void> markAllNotificationsRead(String userId) async {
  final batch = _db.batch();
  final snapshot = await _db
      .collection('notifications')
      .doc(userId)
      .collection('items')
      .where('isRead', isEqualTo: false)
      .get();

  for (var doc in snapshot.docs) {
    batch.update(doc.reference, {'isRead': true});
  }
  await batch.commit();
}

// Flick gönder (görev at)
static Future<void> sendFlick({
  required String fromUserId,
  required String toUsername,
  required String taskId,
  required String taskText,
}) async {
  try {
    // Kullanıcıyı username ile bul
    QuerySnapshot userQuery = await _db
        .collection('users')
        .where('username', isEqualTo: toUsername)
        .limit(1)
        .get();

    if (userQuery.docs.isEmpty) {
      throw Exception('Kullanıcı bulunamadı');
    }

    final toUserId = userQuery.docs.first.id;

    // Flick kaydını oluştur
    await _db.collection('sent_flicks').add({
      'fromUserId': fromUserId,
      'toUserId': toUserId,
      'taskId': taskId,
      'taskText': taskText,
      'status': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
    });

    // Bildirim gönder
    await sendNotification(
      toUserId: toUserId,
      fromUserId: fromUserId,
      type: 'flick_sent',
      message: 'Sana bir Flick gönderildi: $taskText',
    );

    // Görev tamamlanma sayısını artır
    await _db.collection('tasks').doc(taskId).update({
      'completionCount': FieldValue.increment(1),
    });

    // XP ver
    await addXP(uid: fromUserId, amount: 50, reason: 'flick_sent');
  } catch (e) {
    print('Flick gönderme hatası: $e');
    rethrow;
  }
}

// ─── XP / Puan Sistemi ───────────────────────────────────────────────

// Kullanıcının XP'sini artır
static Future<void> addXP({
  required String uid,
  required int amount,
  String reason = 'action',
}) async {
  try {
    final batch = _db.batch();

    // Ana kullanıcı dökümanında points artır
    final userRef = _db.collection('users').doc(uid);
    batch.update(userRef, {
      'points': FieldValue.increment(amount),
    });

    // Geçmiş logu
    final logRef = _db
        .collection('users')
        .doc(uid)
        .collection('xp_history')
        .doc();
    batch.set(logRef, {
      'amount': amount,
      'reason': reason,
      'createdAt': FieldValue.serverTimestamp(),
    });

    await batch.commit();

    // Haftalık leaderboard'u güncelle
    final userDoc = await userRef.get();
    final username = userDoc.exists
        ? (userDoc.data() as Map<String, dynamic>)['username'] ?? uid
        : uid;
    await _updateWeeklyLeaderboard(uid: uid, username: username, amount: amount);

    // Rozet kontrolü — XP sonrası
    try {
      final freshDoc = await _db.collection('users').doc(uid).get();
      if (freshDoc.exists) {
        await BadgeService.checkAndAwardBadges(
          uid: uid,
          userData: freshDoc.data() as Map<String, dynamic>,
        );
      }
    } catch (_) {}
  } catch (e) {
    print('XP ekleme hatası: $e');
  }
}

// Kullanıcının XP'sini getir
static Future<int> getUserXp(String uid) async {
  try {
    final doc = await _db.collection('users').doc(uid).get();
    if (doc.exists) {
      return (doc.data() as Map<String, dynamic>)['points'] ?? 0;
    }
    return 0;
  } catch (e) {
    return 0;
  }
}

// ─── Liderlik Tablosu ───────────────────────────────────────────────

/// ISO-8601 haftasını döndür: "2026-W17" formatında
static String _currentWeekKey() {
  final now = DateTime.now();
  // Pazartesi 1, Pazar 7 — haftanın başı
  final monday = now.subtract(Duration(days: now.weekday - 1));
  final weekNumber = ((monday.difference(DateTime(monday.year, 1, 1)).inDays) / 7).ceil();
  return '${monday.year}-W${weekNumber.toString().padLeft(2, '0')}';
}

/// Haftalık sıralama
static Future<List<Map<String, dynamic>>> getWeeklyLeaderboard({int limit = 20}) async {
  try {
    final weekKey = _currentWeekKey();
    final snapshot = await _db
        .collection('leaderboard_weekly')
        .doc(weekKey)
        .collection('entries')
        .orderBy('weeklyPoints', descending: true)
        .limit(limit)
        .get();

    if (snapshot.docs.isEmpty) return [];

    return snapshot.docs
        .map((doc) => {
              'uid': doc.id,
              ...doc.data(),
              'points': doc.data()['weeklyPoints'] ?? 0,
            })
        .toList();
  } catch (e) {
    print('Haftalık liderlik tablosu hatası: $e');
    return [];
  }
}

/// Tüm zamanlar sıralaması
static Future<List<Map<String, dynamic>>> getAllTimeLeaderboard({int limit = 20}) async {
  try {
    final snapshot = await _db
        .collection('users')
        .orderBy('points', descending: true)
        .limit(limit)
        .get();

    return snapshot.docs
        .map((doc) => {
              'uid': doc.id,
              ...doc.data() as Map<String, dynamic>,
            })
        .toList();
  } catch (e) {
    print('Tüm zamanlar liderlik tablosu hatası: $e');
    return [];
  }
}

/// Haftalık leaderboard entry güncelle
static Future<void> _updateWeeklyLeaderboard({
  required String uid,
  required String username,
  required int amount,
}) async {
  try {
    final weekKey = _currentWeekKey();
    final ref = _db
        .collection('leaderboard_weekly')
        .doc(weekKey)
        .collection('entries')
        .doc(uid);

    await ref.set({
      'uid': uid,
      'username': username,
      'weeklyPoints': FieldValue.increment(amount),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  } catch (e) {
    print('Haftalık leaderboard güncelleme hatası: $e');
  }
}

// Kullanıcı ara
static Future<List<Map<String, dynamic>>> searchUsers(String query) async {
  try {
    final snapshot = await _db
        .collection('users')
        .where('username', isGreaterThanOrEqualTo: query.toLowerCase())
        .where('username', isLessThanOrEqualTo: '${query.toLowerCase()}\uf8ff')
        .limit(10)
        .get();

    return snapshot.docs
        .map((doc) => {'id': doc.id, ...doc.data()})
        .toList();
  } catch (e) {
    print('Kullanıcı arama hatası: $e');
    return [];
  }
}

// Görev ara
static Future<List<Map<String, dynamic>>> searchTasks(String query) async {
  try {
    final snapshot = await _db
        .collection('tasks')
        .where('isActive', isEqualTo: true)
        .get();

    return snapshot.docs
        .map((doc) => {'id': doc.id, ...doc.data()})
        .where((task) =>
            task['text'].toString().toLowerCase().contains(query.toLowerCase()) ||
            task['category'].toString().toLowerCase().contains(query.toLowerCase()))
        .toList();
  } catch (e) {
    print('Görev arama hatası: $e');
    return [];
  }
}
// Takip et
static Future<void> followUser({
  required String fromUserId,
  required String toUserId,
}) async {
  try {
    final batch = _db.batch();

    // Takip eden listesine ekle
    batch.set(
      _db.collection('users').doc(fromUserId).collection('following').doc(toUserId),
      {'userId': toUserId, 'createdAt': FieldValue.serverTimestamp()},
    );

    // Takipçi listesine ekle
    batch.set(
      _db.collection('users').doc(toUserId).collection('followers').doc(fromUserId),
      {'userId': fromUserId, 'createdAt': FieldValue.serverTimestamp()},
    );

    // Sayaçları güncelle
    batch.update(
      _db.collection('users').doc(fromUserId),
      {'followingCount': FieldValue.increment(1)},
    );
    batch.update(
      _db.collection('users').doc(toUserId),
      {'followerCount': FieldValue.increment(1)},
    );

    await batch.commit();

    // Bildirim gönder
    await sendNotification(
      toUserId: toUserId,
      fromUserId: fromUserId,
      type: 'follow',
      message: 'Seni takip etmeye başladı!',
    );

    // Rozet kontrolü — takipçi sayısı arttı
    try {
      final toDoc = await _db.collection('users').doc(toUserId).get();
      if (toDoc.exists) {
        await BadgeService.checkAndAwardBadges(
          uid: toUserId,
          userData: toDoc.data() as Map<String, dynamic>,
        );
      }
    } catch (_) {}
  } catch (e) {
    print('Takip hatası: $e');
  }
}

// Takibi bırak
static Future<void> unfollowUser({
  required String fromUserId,
  required String toUserId,
}) async {
  try {
    final batch = _db.batch();

    batch.delete(
      _db.collection('users').doc(fromUserId).collection('following').doc(toUserId),
    );

    batch.delete(
      _db.collection('users').doc(toUserId).collection('followers').doc(fromUserId),
    );

    batch.update(
      _db.collection('users').doc(fromUserId),
      {'followingCount': FieldValue.increment(-1)},
    );
    batch.update(
      _db.collection('users').doc(toUserId),
      {'followerCount': FieldValue.increment(-1)},
    );

    await batch.commit();
  } catch (e) {
    print('Takip bırakma hatası: $e');
  }
}

// Takip ediyor mu kontrol et
static Future<bool> isFollowing({
  required String fromUserId,
  required String toUserId,
}) async {
  try {
    final doc = await _db
        .collection('users')
        .doc(fromUserId)
        .collection('following')
        .doc(toUserId)
        .get();
    return doc.exists;
  } catch (e) {
    return false;
  }
}
// Kullanıcı adı müsait mi kontrol et
static Future<bool> isUsernameAvailable(String username) async {
  try {
    final snapshot = await _db
        .collection('users')
        .where('username', isEqualTo: username.toLowerCase())
        .limit(1)
        .get();
    return snapshot.docs.isEmpty;
  } catch (e) {
    return false;
  }
}
// Profil güncelle (bio, displayName, username)
  static Future<void> updateProfile({
    required String uid,
    String? bio,
    String? displayName,
    String? photoUrl,
  }) async {
    try {
      final Map<String, dynamic> updates = {};
      if (bio != null) updates['bio'] = bio;
      if (displayName != null) updates['displayName'] = displayName;
      if (photoUrl != null) updates['photoUrl'] = photoUrl;
      if (updates.isEmpty) return;
      await _db.collection('users').doc(uid).update(updates);
    } catch (e) {
      print('Profil güncelleme hatası: $e');
      rethrow;
    }
  }

  // Bio güncelle (geriye dönük uyumluluk)
  static Future<void> updateBio({
    required String uid,
    required String bio,
  }) async {
    await updateProfile(uid: uid, bio: bio);
  }

  // ─── Yorum Sistemi ───────────────────────────────────────────────

  // Yorum ekle
  static Future<void> addComment({
    required String taskId,
    required String userId,
    required String text,
    String? replyToId,
  }) async {
    try {
      // Kullanıcı bilgisini al
      final userDoc = await _db.collection('users').doc(userId).get();
      final username = userDoc.exists
          ? (userDoc.data() as Map<String, dynamic>)['username'] ?? userId
          : userId;

      final commentRef = _db
          .collection('tasks')
          .doc(taskId)
          .collection('comments')
          .doc();

      await commentRef.set({
        'id': commentRef.id,
        'taskId': taskId,
        'userId': userId,
        'username': username,
        'text': text,
        'likeCount': 0,
        'likedBy': [],
        'replyToId': replyToId,
        'createdAt': FieldValue.serverTimestamp(),
      });

      // Görevin yorum sayısını artır
      await _db.collection('tasks').doc(taskId).update({
        'commentCount': FieldValue.increment(1),
      });
    } catch (e) {
      print('Yorum ekleme hatası: $e');
      rethrow;
    }
  }

  // Yorumları getir
  static Future<List<Map<String, dynamic>>> getComments(String taskId) async {
    try {
      final snapshot = await _db
          .collection('tasks')
          .doc(taskId)
          .collection('comments')
          .orderBy('createdAt', descending: false)
          .limit(100)
          .get();

      return snapshot.docs
          .map((doc) => {'id': doc.id, ...doc.data()})
          .toList();
    } catch (e) {
      print('Yorumları getirme hatası: $e');
      return [];
    }
  }

  // Yorumları stream olarak dinle
  static Stream<List<Map<String, dynamic>>> streamComments(String taskId) {
    return _db
        .collection('tasks')
        .doc(taskId)
        .collection('comments')
        .orderBy('createdAt', descending: false)
        .limit(100)
        .snapshots()
        .map((snap) =>
            snap.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList());
  }

  // Yorumu beğen / beğeniyi kaldır
  static Future<void> likeComment({
    required String taskId,
    required String commentId,
    required String userId,
    required bool isLiked,
  }) async {
    try {
      final ref = _db
          .collection('tasks')
          .doc(taskId)
          .collection('comments')
          .doc(commentId);

      if (isLiked) {
        await ref.update({
          'likeCount': FieldValue.increment(1),
          'likedBy': FieldValue.arrayUnion([userId]),
        });
      } else {
        await ref.update({
          'likeCount': FieldValue.increment(-1),
          'likedBy': FieldValue.arrayRemove([userId]),
        });
      }
    } catch (e) {
      print('Yorum beğeni hatası: $e');
    }
  }

  // Yorumu sil
  static Future<void> deleteComment({
    required String taskId,
    required String commentId,
  }) async {
    try {
      await _db
          .collection('tasks')
          .doc(taskId)
          .collection('comments')
          .doc(commentId)
          .delete();

      await _db.collection('tasks').doc(taskId).update({
        'commentCount': FieldValue.increment(-1),
      });
    } catch (e) {
      print('Yorum silme hatası: $e');
    }
  }

  // ─── Engelleme Sistemi ────────────────────────────────────────────

  static Future<void> blockUser({
    required String fromUserId,
    required String toUserId,
  }) async {
    try {
      await _db
          .collection('users')
          .doc(fromUserId)
          .collection('blocked')
          .doc(toUserId)
          .set({'blockedAt': FieldValue.serverTimestamp()});
      // Takipleşiyorlarsa ikisini de kaldır
      await unfollowUser(fromUserId: fromUserId, toUserId: toUserId);
      await unfollowUser(fromUserId: toUserId, toUserId: fromUserId);
    } catch (e) {
      print('Engelleme hatası: $e');
    }
  }

  static Future<void> unblockUser({
    required String fromUserId,
    required String toUserId,
  }) async {
    try {
      await _db
          .collection('users')
          .doc(fromUserId)
          .collection('blocked')
          .doc(toUserId)
          .delete();
    } catch (e) {
      print('Engel kaldırma hatası: $e');
    }
  }

  static Future<bool> isBlocked({
    required String fromUserId,
    required String toUserId,
  }) async {
    try {
      final doc = await _db
          .collection('users')
          .doc(fromUserId)
          .collection('blocked')
          .doc(toUserId)
          .get();
      return doc.exists;
    } catch (e) {
      return false;
    }
  }

  static Future<List<Map<String, dynamic>>> getBlockedUsers(String uid) async {
    try {
      final snap = await _db
          .collection('users')
          .doc(uid)
          .collection('blocked')
          .get();
      return snap.docs.map((d) => {'userId': d.id, ...d.data()}).toList();
    } catch (e) {
      return [];
    }
  }

  // ─── Şikayet Sistemi ─────────────────────────────────────────────

  static Future<void> reportContent({
    required String reporterId,
    required String contentId,
    required String contentType, // 'flick' | 'user' | 'comment' | 'task'
    required String reason,
    String? extraNote,
  }) async {
    try {
      await _db.collection('reports').add({
        'reporterId': reporterId,
        'contentId': contentId,
        'contentType': contentType,
        'reason': reason,
        'extraNote': extraNote ?? '',
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Şikayet hatası: $e');
    }
  }

  // ─── Görev Öneri Sistemi ─────────────────────────────────────────

  static Future<void> suggestTask({
    required String userId,
    required String text,
    required String category,
    String? description,
  }) async {
    try {
      // Kullanıcı bilgisi al
      final userDoc = await _db.collection('users').doc(userId).get();
      final username = userDoc.exists
          ? (userDoc.data() as Map<String, dynamic>)['username'] ?? userId
          : userId;

      await _db.collection('task_suggestions').add({
        'userId': userId,
        'username': username,
        'text': text,
        'category': category,
        'description': description ?? '',
        'status': 'pending', // pending | approved | rejected
        'voteCount': 0,
        'votedBy': [],
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Görev öneri hatası: $e');
      rethrow;
    }
  }

  static Future<List<Map<String, dynamic>>> getTaskSuggestions({
    String status = 'pending',
    int limit = 20,
  }) async {
    try {
      final snap = await _db
          .collection('task_suggestions')
          .where('status', isEqualTo: status)
          .orderBy('voteCount', descending: true)
          .limit(limit)
          .get();
      return snap.docs.map((d) => {'id': d.id, ...d.data()}).toList();
    } catch (e) {
      return [];
    }
  }

  static Future<void> voteTaskSuggestion({
    required String suggestionId,
    required String userId,
    required bool isUpvote,
  }) async {
    try {
      final ref = _db.collection('task_suggestions').doc(suggestionId);
      if (isUpvote) {
        await ref.update({
          'voteCount': FieldValue.increment(1),
          'votedBy': FieldValue.arrayUnion([userId]),
        });
      } else {
        await ref.update({
          'voteCount': FieldValue.increment(-1),
          'votedBy': FieldValue.arrayRemove([userId]),
        });
      }
    } catch (e) {
      print('Öneri oy hatası: $e');
    }
  }
}