import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/theme/app_colors.dart';
import '../../services/firestore_service.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen>
    with SingleTickerProviderStateMixin {
  final String? _uid = FirebaseAuth.instance.currentUser?.uid;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  // Demo bildirimler — Firestore boşken gösterilir
  final List<Map<String, dynamic>> _demoNotifs = [
    {
      'id': 'd1',
      'type': 'vote',
      'message': 'ayse.demir videounu beğendi 🔥',
      'isRead': false,
      'createdAt': null,
      '_demoTime': '2 dk önce',
      'actor': 'A',
    },
    {
      'id': 'd2',
      'type': 'follow',
      'message': 'mert.can seni takip etmeye başladı',
      'isRead': false,
      'createdAt': null,
      '_demoTime': '15 dk önce',
      'actor': 'M',
    },
    {
      'id': 'd3',
      'type': 'flick_sent',
      'message': 'selin.y sana bir Flick gönderdi: "30 saniyede güldür"',
      'isRead': false,
      'createdAt': null,
      '_demoTime': '1 sa önce',
      'actor': 'S',
    },
    {
      'id': 'd4',
      'type': 'badge',
      'message': '🏅 Yeni rozet kazandın: İlk Flick!',
      'isRead': true,
      'createdAt': null,
      '_demoTime': '3 sa önce',
      'actor': '🏅',
    },
    {
      'id': 'd5',
      'type': 'daily',
      'message': '⚡ Günlük görevin hazır, XP kazanmaya başla!',
      'isRead': true,
      'createdAt': null,
      '_demoTime': 'Dün',
      'actor': '⚡',
    },
    {
      'id': 'd6',
      'type': 'vote',
      'message': 'kaan.s ve 12 kişi daha videounu beğendi',
      'isRead': true,
      'createdAt': null,
      '_demoTime': 'Dün',
      'actor': 'K',
    },
  ];

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    );
    _fadeController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  IconData _getIcon(String type) {
    switch (type) {
      case 'flick_sent':
        return Icons.bolt_rounded;
      case 'vote':
        return Icons.favorite_rounded;
      case 'follow':
        return Icons.person_add_rounded;
      case 'daily':
        return Icons.star_rounded;
      case 'badge':
        return Icons.emoji_events_rounded;
      default:
        return Icons.notifications_rounded;
    }
  }

  Color _getIconColor(String type) {
    switch (type) {
      case 'flick_sent':
        return AppColors.primary;
      case 'vote':
        return const Color(0xFFFF3B5C);
      case 'follow':
        return const Color(0xFF34C759);
      case 'daily':
        return AppColors.warning;
      case 'badge':
        return const Color(0xFFFFD700);
      default:
        return AppColors.textSecondary;
    }
  }

  String _timeAgo(dynamic timestamp, String? demoTime) {
    if (demoTime != null) return demoTime;
    if (timestamp == null) return '';
    try {
      final date = timestamp.toDate();
      final diff = DateTime.now().difference(date);
      if (diff.inMinutes < 1) return 'Az önce';
      if (diff.inMinutes < 60) return '${diff.inMinutes} dk önce';
      if (diff.inHours < 24) return '${diff.inHours} sa önce';
      if (diff.inDays == 1) return 'Dün';
      return '${diff.inDays} gün önce';
    } catch (e) {
      return '';
    }
  }

  String _getActorInitial(Map<String, dynamic> n) {
    if (n['actor'] != null) return n['actor'] as String;
    final msg = n['message'] as String? ?? '';
    if (msg.isNotEmpty && RegExp(r'^[A-Za-z]').hasMatch(msg)) {
      return msg[0].toUpperCase();
    }
    return '?';
  }

  Future<void> _markAllRead() async {
    if (_uid == null) return;
    HapticFeedback.lightImpact();
    await FirestoreService.markAllNotificationsRead(_uid!);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: NestedScrollView(
        headerSliverBuilder: (_, __) => [_buildSliverAppBar()],
        body: _uid == null ? _buildLoginPrompt() : _buildNotifStream(),
      ),
    );
  }

  Widget _buildSliverAppBar() {
    return SliverAppBar(
      backgroundColor: AppColors.background,
      expandedHeight: 100,
      floating: false,
      pinned: true,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppColors.primary.withOpacity(0.12),
                AppColors.background,
              ],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Bildirimler',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                        ),
                      ),
                      Text(
                        'Tüm aktivitelerini takip et',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.45),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  // Tümünü oku butonu
                  if (_uid != null)
                    GestureDetector(
                      onTap: _markAllRead,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          color: AppColors.primary.withOpacity(0.12),
                          border: Border.all(
                            color: AppColors.primary.withOpacity(0.3),
                          ),
                        ),
                        child: const Text(
                          'Tümünü oku',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoginPrompt() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: AppColors.card,
              border: Border.all(color: AppColors.border),
            ),
            child: const Icon(Icons.lock_outline_rounded, color: AppColors.textMuted, size: 36),
          ),
          const SizedBox(height: 16),
          const Text(
            'Giriş yapman gerekiyor',
            style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _buildNotifStream() {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: FirestoreService.getNotifications(_uid!),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primary, strokeWidth: 2),
          );
        }

        final raw = snapshot.data ?? [];
        final notifications = raw.isEmpty ? _demoNotifs : raw;

        if (notifications.isEmpty) {
          return _buildEmpty();
        }

        // Grup: Yeni (okunmamış) / Daha önce (okunan)
        final unread = notifications.where((n) => n['isRead'] == false).toList();
        final read = notifications.where((n) => n['isRead'] != false).toList();

        return FadeTransition(
          opacity: _fadeAnimation,
          child: RefreshIndicator(
            color: AppColors.primary,
            backgroundColor: AppColors.card,
            onRefresh: () async {
              await Future.delayed(const Duration(milliseconds: 500));
            },
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                if (unread.isNotEmpty) ...[
                  _buildSectionHeader('Yeni', unread.length),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (ctx, i) => _buildNotifCard(unread[i], isUnread: true),
                        childCount: unread.length,
                      ),
                    ),
                  ),
                ],
                if (read.isNotEmpty) ...[
                  _buildSectionHeader('Daha Önce', null),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (ctx, i) => _buildNotifCard(read[i], isUnread: false),
                        childCount: read.length,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSectionHeader(String title, int? count) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
        child: Row(
          children: [
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (count != null) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: const Color(0xFFFF3B5C).withOpacity(0.15),
                  border: Border.all(
                    color: const Color(0xFFFF3B5C).withOpacity(0.4),
                  ),
                ),
                child: Text(
                  '$count',
                  style: const TextStyle(
                    color: Color(0xFFFF3B5C),
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildNotifCard(Map<String, dynamic> n, {required bool isUnread}) {
    final type = n['type'] as String? ?? '';
    final iconColor = _getIconColor(type);
    final icon = _getIcon(type);
    final actor = _getActorInitial(n);
    final timeStr = _timeAgo(n['createdAt'], n['_demoTime'] as String?);
    final isEmoji = actor.length > 1 || !RegExp(r'^[A-Z]$').hasMatch(actor);

    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        if (_uid != null && n['id'] != null && !n.containsKey('_demoTime')) {
          FirestoreService.markNotificationRead(
            userId: _uid!,
            notifId: n['id'],
          );
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: isUnread
              ? AppColors.primary.withOpacity(0.06)
              : AppColors.card,
          border: Border.all(
            color: isUnread
                ? AppColors.primary.withOpacity(0.2)
                : AppColors.border,
            width: isUnread ? 1.2 : 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Avatar + icon overlay
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: iconColor.withOpacity(0.15),
                    border: Border.all(
                      color: iconColor.withOpacity(isUnread ? 0.5 : 0.25),
                      width: 1.5,
                    ),
                  ),
                  child: Center(
                    child: isEmoji
                        ? Text(actor, style: const TextStyle(fontSize: 20))
                        : Text(
                            actor,
                            style: TextStyle(
                              color: iconColor,
                              fontWeight: FontWeight.w800,
                              fontSize: 18,
                            ),
                          ),
                  ),
                ),
                // Tip ikonu — sağ alt
                Positioned(
                  bottom: -2,
                  right: -4,
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: iconColor,
                      border: Border.all(color: AppColors.background, width: 1.5),
                    ),
                    child: Icon(icon, color: Colors.white, size: 11),
                  ),
                ),
              ],
            ),

            const SizedBox(width: 13),

            // Mesaj + zaman
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    n['message'] ?? '',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: isUnread ? FontWeight.w700 : FontWeight.w500,
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),
                  if (timeStr.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      timeStr,
                      style: TextStyle(
                        color: isUnread
                            ? AppColors.primary.withOpacity(0.8)
                            : AppColors.textMuted,
                        fontSize: 11,
                        fontWeight: isUnread ? FontWeight.w600 : FontWeight.w400,
                      ),
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(width: 8),

            // Okunmamış nokta
            if (isUnread)
              Container(
                width: 9,
                height: 9,
                decoration: BoxDecoration(
                  color: const Color(0xFFFF3B5C),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFF3B5C).withOpacity(0.5),
                      blurRadius: 6,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: LinearGradient(
                colors: [
                  AppColors.primary.withOpacity(0.15),
                  AppColors.primary.withOpacity(0.05),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              border: Border.all(color: AppColors.primary.withOpacity(0.2)),
            ),
            child: const Icon(
              Icons.notifications_none_rounded,
              color: AppColors.primary,
              size: 42,
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Henüz bildirim yok',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Birisi seni takip ettiğinde veya\nFlick gönderdiğinde burada görünecek.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withOpacity(0.45),
              fontSize: 13,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}