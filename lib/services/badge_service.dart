import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

/// ─── Rozet Tanım Modeli ───────────────────────────────────────────────────
enum BadgeCategory {
  starter,   // Başlangıç
  activity,  // Aktivite
  social,    // Sosyal
  xp,        // XP / Seviye
  special,   // Özel
}

class BadgeDefinition {
  final String id;
  final String name;
  final String description;
  final IconData icon;
  final BadgeCategory category;
  final Color Function() color; // runtime renk fonksiyonu
  final String rarity; // 'common' | 'rare' | 'epic' | 'legendary'

  const BadgeDefinition({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.category,
    required this.color,
    required this.rarity,
  });
}

// Renk sabitleri (Color importu olmadan)
class _BC {
  static const int purple = 0xFF7B2FBE;
  static const int gold = 0xFFFFD700;
  static const int orange = 0xFFFF9500;
  static const int green = 0xFF34C759;
  static const int pink = 0xFFFF3B5C;
  static const int blue = 0xFF007AFF;
  static const int teal = 0xFF5AC8FA;
  static const int red = 0xFFFF3B30;
  static const int amber = 0xFFFFC107;
  static const int cyan = 0xFF00BCD4;
  static const int indigo = 0xFF3F51B5;
}

/// ─── Kazanılmış Rozet Modeli ─────────────────────────────────────────────
class EarnedBadge {
  final String badgeId;
  final DateTime earnedAt;
  final bool isNew;

  const EarnedBadge({
    required this.badgeId,
    required this.earnedAt,
    required this.isNew,
  });

  factory EarnedBadge.fromMap(Map<String, dynamic> map) {
    return EarnedBadge(
      badgeId: map['badgeId'] as String,
      earnedAt: (map['earnedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isNew: map['isNew'] as bool? ?? false,
    );
  }
}

/// ─── Ana Rozet Servisi ────────────────────────────────────────────────────
class BadgeService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ── Tüm Rozet Tanımları ──────────────────────────────────────────────────
  static const List<Map<String, dynamic>> allBadges = [
    // ── Başlangıç ──────────────────────────────────────────────────────────
    {
      'id': 'welcome',
      'name': 'Hoş Geldin!',
      'description': 'Flick ailesine katıldın',
      'icon': Icons.waving_hand_rounded,
      'category': 'starter',
      'rarity': 'common',
      'color': _BC.purple,
    },
    {
      'id': 'first_flick',
      'name': 'İlk Adım',
      'description': 'İlk görevini tamamladın',
      'icon': Icons.rocket_launch_rounded,
      'category': 'starter',
      'rarity': 'common',
      'color': _BC.orange,
    },
    {
      'id': 'profile_complete',
      'name': 'Kimlik',
      'description': 'Profilini eksiksiz doldurdun',
      'icon': Icons.badge_rounded,
      'category': 'starter',
      'rarity': 'common',
      'color': _BC.blue,
    },
    {
      'id': 'first_like',
      'name': 'Beğeni',
      'description': 'İlk defa birine beğeni attın',
      'icon': Icons.favorite_rounded,
      'category': 'starter',
      'rarity': 'common',
      'color': _BC.pink,
    },
    {
      'id': 'first_comment',
      'name': 'Söz Hakkı',
      'description': 'İlk yorumunu yaptın',
      'icon': Icons.chat_bubble_rounded,
      'category': 'starter',
      'rarity': 'common',
      'color': _BC.teal,
    },

    // ── Aktivite ───────────────────────────────────────────────────────────
    {
      'id': 'flick_5',
      'name': 'Ritim',
      'description': '5 görev tamamladın',
      'icon': Icons.track_changes_rounded,
      'category': 'activity',
      'rarity': 'common',
      'color': _BC.orange,
    },
    {
      'id': 'flick_10',
      'name': 'Azimli',
      'description': '10 görev tamamladın',
      'icon': Icons.fitness_center_rounded,
      'category': 'activity',
      'rarity': 'common',
      'color': _BC.green,
    },
    {
      'id': 'flick_25',
      'name': 'Maratoncı',
      'description': '25 görev tamamladın',
      'icon': Icons.directions_run_rounded,
      'category': 'activity',
      'rarity': 'rare',
      'color': _BC.blue,
    },
    {
      'id': 'flick_50',
      'name': 'Çılgın',
      'description': '50 görev tamamladın',
      'icon': Icons.local_fire_department_rounded,
      'category': 'activity',
      'rarity': 'rare',
      'color': _BC.pink,
    },
    {
      'id': 'flick_100',
      'name': 'Yüzlük',
      'description': '100 görev tamamladın — Efsanesin!',
      'icon': Icons.workspace_premium_rounded,
      'category': 'activity',
      'rarity': 'legendary',
      'color': _BC.gold,
    },
    {
      'id': 'commenter_10',
      'name': 'Konuşkan',
      'description': '10 yorum yaptın',
      'icon': Icons.forum_rounded,
      'category': 'activity',
      'rarity': 'rare',
      'color': _BC.cyan,
    },
    {
      'id': 'commenter_50',
      'name': 'Eleştirmen',
      'description': '50 yorum yaptın',
      'icon': Icons.rate_review_rounded,
      'category': 'activity',
      'rarity': 'epic',
      'color': _BC.indigo,
    },
    {
      'id': 'liker_50',
      'name': 'Sevgi Dolu',
      'description': '50 gönderi beğendin',
      'icon': Icons.volunteer_activism_rounded,
      'category': 'activity',
      'rarity': 'rare',
      'color': _BC.pink,
    },

    // ── Sosyal ─────────────────────────────────────────────────────────────
    {
      'id': 'first_follow',
      'name': 'Sosyal',
      'description': 'İlk takipçini kazandın',
      'icon': Icons.group_add_rounded,
      'category': 'social',
      'rarity': 'common',
      'color': _BC.green,
    },
    {
      'id': 'popular_10',
      'name': 'Popüler',
      'description': '10 takipçiye ulaştın',
      'icon': Icons.star_border_rounded,
      'category': 'social',
      'rarity': 'common',
      'color': _BC.gold,
    },
    {
      'id': 'popular_50',
      'name': 'Influencer',
      'description': '50 takipçiye ulaştın',
      'icon': Icons.campaign_rounded,
      'category': 'social',
      'rarity': 'rare',
      'color': _BC.orange,
    },
    {
      'id': 'popular_100',
      'name': 'Fenomen',
      'description': '100 takipçiye ulaştın',
      'icon': Icons.cruelty_free_rounded,
      'category': 'social',
      'rarity': 'epic',
      'color': _BC.pink,
    },
    {
      'id': 'most_liked',
      'name': 'Gözde',
      'description': 'Gönderilerin toplam 50 beğeni aldı',
      'icon': Icons.favorite_border_rounded,
      'category': 'social',
      'rarity': 'epic',
      'color': _BC.red,
    },

    // ── XP / Seviye ────────────────────────────────────────────────────────
    {
      'id': 'xp_500',
      'name': 'Enerjik',
      'description': '500 XP kazandın',
      'icon': Icons.bolt_rounded,
      'category': 'xp',
      'rarity': 'common',
      'color': _BC.gold,
    },
    {
      'id': 'xp_1000',
      'name': 'Güçlü',
      'description': '1.000 XP kazandın',
      'icon': Icons.diamond_rounded,
      'category': 'xp',
      'rarity': 'rare',
      'color': _BC.teal,
    },
    {
      'id': 'xp_2500',
      'name': 'Elit',
      'description': '2.500 XP kazandın',
      'icon': Icons.military_tech_rounded,
      'category': 'xp',
      'rarity': 'epic',
      'color': _BC.purple,
    },
    {
      'id': 'xp_5000',
      'name': 'Efsane XP',
      'description': '5.000 XP kazandın — Zirvedesin!',
      'icon': Icons.emoji_events_rounded,
      'category': 'xp',
      'rarity': 'legendary',
      'color': _BC.gold,
    },
    {
      'id': 'level_max',
      'name': 'Zirve',
      'description': 'Maksimum seviyeye ulaştın',
      'icon': Icons.nights_stay_rounded,
      'category': 'xp',
      'rarity': 'legendary',
      'color': _BC.purple,
    },

    // ── Özel ────────────────────────────────────────────────────────────────
    {
      'id': 'streak_3',
      'name': 'Seri',
      'description': '3 gün arka arkaya giriş yaptın',
      'icon': Icons.whatshot_rounded,
      'category': 'special',
      'rarity': 'rare',
      'color': _BC.orange,
    },
    {
      'id': 'streak_7',
      'name': 'Haftacı',
      'description': '7 gün arka arkaya giriş yaptın',
      'icon': Icons.calendar_month_rounded,
      'category': 'special',
      'rarity': 'epic',
      'color': _BC.pink,
    },
    {
      'id': 'streak_30',
      'name': 'Aylıkcı',
      'description': '30 gün arka arkaya giriş yaptın!',
      'icon': Icons.event_available_rounded,
      'category': 'special',
      'rarity': 'legendary',
      'color': _BC.gold,
    },
    {
      'id': 'verified',
      'name': 'Doğrulanmış',
      'description': 'Hesabın doğrulandı',
      'icon': Icons.verified_rounded,
      'category': 'special',
      'rarity': 'special',
      'color': _BC.blue,
    },
    {
      'id': 'early_adopter',
      'name': 'Öncü',
      'description': 'İlk kullanıcılardan biri oldun',
      'icon': Icons.flag_circle_rounded,
      'category': 'special',
      'rarity': 'special',
      'color': _BC.purple,
    },
    {
      'id': 'bug_hunter',
      'name': 'Avcı',
      'description': 'Hata buldun veya geri bildirim sağladın',
      'icon': Icons.bug_report_rounded,
      'category': 'special',
      'rarity': 'epic',
      'color': _BC.green,
    },
  ];

  // ── Rozet tanımını id ile bul ─────────────────────────────────────────────
  static Map<String, dynamic>? getDefinition(String badgeId) {
    try {
      return allBadges.firstWhere((b) => b['id'] == badgeId);
    } catch (_) {
      return null;
    }
  }

  // ── Nadir rengi ───────────────────────────────────────────────────────────
  static int rarityColor(String rarity) {
    switch (rarity) {
      case 'legendary': return _BC.gold;
      case 'epic':      return _BC.purple;
      case 'rare':      return _BC.blue;
      case 'special':   return _BC.teal;
      default:          return 0xFF888888;
    }
  }

  static String rarityLabel(String rarity) {
    switch (rarity) {
      case 'legendary': return 'Efsane';
      case 'epic':      return 'Epik';
      case 'rare':      return 'Nadir';
      case 'special':   return 'Özel';
      default:          return 'Yaygın';
    }
  }

  static String categoryLabel(String category) {
    switch (category) {
      case 'starter':  return 'Başlangıç';
      case 'activity': return 'Aktivite';
      case 'social':   return 'Sosyal';
      case 'xp':       return 'XP & Seviye';
      case 'special':  return 'Özel';
      default:         return category;
    }
  }

  // ── Kazanılan rozet listesini stream olarak getir ─────────────────────────
  static Stream<List<String>> getEarnedBadgeIdsStream(String uid) {
    return _db
        .collection('users')
        .doc(uid)
        .collection('badges')
        .snapshots()
        .map((snap) => snap.docs.map((d) => d.id).toList());
  }

  // ── Tek seferlik kazanılan rozet id listesi ───────────────────────────────
  static Future<List<String>> getEarnedBadgeIds(String uid) async {
    try {
      final snap = await _db
          .collection('users')
          .doc(uid)
          .collection('badges')
          .get();
      return snap.docs.map((d) => d.id).toList();
    } catch (_) {
      return [];
    }
  }

  // ── Rozeti Firestore'a kaydet ─────────────────────────────────────────────
  static Future<bool> awardBadge({
    required String uid,
    required String badgeId,
  }) async {
    try {
      final ref = _db
          .collection('users')
          .doc(uid)
          .collection('badges')
          .doc(badgeId);

      final doc = await ref.get();
      if (doc.exists) return false; // Zaten kazanılmış

      await ref.set({
        'badgeId': badgeId,
        'earnedAt': FieldValue.serverTimestamp(),
        'isNew': true,
      });

      // Kullanıcı dökümanında badge listesini de güncelle
      await _db.collection('users').doc(uid).update({
        'badges': FieldValue.arrayUnion([badgeId]),
      });

      return true; // Yeni kazanıldı
    } catch (e) {
      print('Badge ödülü hatası: $e');
      return false;
    }
  }

  // ── Yeni rozeti okundu olarak işaretle ───────────────────────────────────
  static Future<void> markBadgeAsRead({
    required String uid,
    required String badgeId,
  }) async {
    try {
      await _db
          .collection('users')
          .doc(uid)
          .collection('badges')
          .doc(badgeId)
          .update({'isNew': false});
    } catch (_) {}
  }

  // ── Kullanıcı verisine göre hangi rozetler kazanıldı kontrol et ───────────
  /// userData: Firestore users dökümanı
  /// Geri döner: Yeni kazanılan badge id listesi
  static Future<List<String>> checkAndAwardBadges({
    required String uid,
    required Map<String, dynamic> userData,
  }) async {
    final earned = await getEarnedBadgeIds(uid);
    final newlyEarned = <String>[];

    final flickCount = (userData['flickCount'] as int?) ?? 0;
    final followerCount = (userData['followerCount'] as int?) ?? 0;
    final points = (userData['points'] as int?) ?? 0;
    final verified = userData['verified'] as bool? ?? false;
    final bio = userData['bio'] as String? ?? '';
    final photoUrl = userData['photoUrl'] as String? ?? '';
    final badges = List<String>.from(userData['badges'] as List? ?? []);
    final streak = (userData['loginStreak'] as int?) ?? 0;
    
    // Yorum ve beğeni sayılarını kullanıcı dökümanında tutmuyorsak varsayılan olarak sıfır alacağız.
    // Proje genişledikçe buralara eklemeler yapılabilir.
    final commentCount = (userData['commentCount'] as int?) ?? 0;
    final likedCount = (userData['likedCount'] as int?) ?? 0; 
    final receivedLikes = (userData['receivedLikes'] as int?) ?? 0; 

    // Seviye hesabı
    int level = 1;
    if (points >= 5000) level = 5;
    else if (points >= 2500) level = 4;
    else if (points >= 1000) level = 3;
    else if (points >= 500) level = 2;

    // Kontrol listesi: [badgeId, koşul]
    final checks = <MapEntry<String, bool>>[
      // Başlangıç
      MapEntry('welcome',          true), // her zaman verilir (ilk kayıtta)
      MapEntry('first_flick',      flickCount >= 1),
      MapEntry('profile_complete', bio.isNotEmpty && photoUrl.isNotEmpty),
      MapEntry('first_like',       likedCount >= 1),
      MapEntry('first_comment',    commentCount >= 1),

      // Aktivite
      MapEntry('flick_5',   flickCount >= 5),
      MapEntry('flick_10',  flickCount >= 10),
      MapEntry('flick_25',  flickCount >= 25),
      MapEntry('flick_50',  flickCount >= 50),
      MapEntry('flick_100', flickCount >= 100),
      MapEntry('commenter_10', commentCount >= 10),
      MapEntry('commenter_50', commentCount >= 50),
      MapEntry('liker_50', likedCount >= 50),

      // Sosyal
      MapEntry('first_follow', followerCount >= 1),
      MapEntry('popular_10',   followerCount >= 10),
      MapEntry('popular_50',   followerCount >= 50),
      MapEntry('popular_100',  followerCount >= 100),
      MapEntry('most_liked', receivedLikes >= 50),

      // XP / Seviye
      MapEntry('xp_500',   points >= 500),
      MapEntry('xp_1000',  points >= 1000),
      MapEntry('xp_2500',  points >= 2500),
      MapEntry('xp_5000',  points >= 5000),
      MapEntry('level_max', level >= 5),

      // Özel
      MapEntry('streak_3', streak >= 3),
      MapEntry('streak_7', streak >= 7),
      MapEntry('streak_30', streak >= 30),
      MapEntry('verified', verified),
    ];

    for (final check in checks) {
      if (check.value && !earned.contains(check.key)) {
        final awarded = await awardBadge(uid: uid, badgeId: check.key);
        if (awarded) {
          newlyEarned.add(check.key);
          // Bildirim gönder
          try {
            final def = getDefinition(check.key);
            if (def != null) {
              await _db
                  .collection('notifications')
                  .doc(uid)
                  .collection('items')
                  .add({
                'type': 'badge',
                'fromUserId': uid,
                'message': '🏆 Yeni rozet kazandın: ${def['name']}!',
                'isRead': false,
                'createdAt': FieldValue.serverTimestamp(),
              });
            }
          } catch (_) {}
        }
      }
    }

    return newlyEarned;
  }

  // ── İlk kayıt rozeti (sadece welcome) ────────────────────────────────────
  static Future<void> awardWelcomeBadge(String uid) async {
    await awardBadge(uid: uid, badgeId: 'welcome');
  }
}
