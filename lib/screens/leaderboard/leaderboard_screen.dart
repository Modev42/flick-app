import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/theme/app_colors.dart';
import '../../services/firestore_service.dart';
import '../../services/xp_service.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<Map<String, dynamic>> _weeklyData = [];
  List<Map<String, dynamic>> _allTimeData = [];
  bool _loadingWeekly = true;
  bool _loadingAllTime = true;
  final String? _currentUid = FirebaseAuth.instance.currentUser?.uid;

  // Demo data — Firestore boşken gösterilir
  final List<Map<String, dynamic>> _demoWeekly = [
    {'username': 'selin.y', 'points': 850, 'flickCount': 17, 'verified': true, 'avatar': 'S'},
    {'username': 'ayse.demir', 'points': 720, 'flickCount': 14, 'verified': true, 'avatar': 'A'},
    {'username': 'mert.can', 'points': 600, 'flickCount': 12, 'verified': false, 'avatar': 'M'},
    {'username': 'deniz.k', 'points': 450, 'flickCount': 9, 'verified': false, 'avatar': 'D'},
    {'username': 'ece.m', 'points': 400, 'flickCount': 8, 'verified': true, 'avatar': 'E'},
    {'username': 'can.t', 'points': 350, 'flickCount': 7, 'verified': false, 'avatar': 'C'},
    {'username': 'zeynep.a', 'points': 300, 'flickCount': 6, 'verified': false, 'avatar': 'Z'},
    {'username': 'burak.y', 'points': 250, 'flickCount': 5, 'verified': false, 'avatar': 'B'},
    {'username': 'merve.d', 'points': 200, 'flickCount': 4, 'verified': false, 'avatar': 'M'},
    {'username': 'kaan.s', 'points': 150, 'flickCount': 3, 'verified': false, 'avatar': 'K'},
  ];

  final List<Map<String, dynamic>> _demoAllTime = [
    {'username': 'ayse.demir', 'points': 12400, 'flickCount': 248, 'verified': true, 'avatar': 'A'},
    {'username': 'selin.y', 'points': 9800, 'flickCount': 196, 'verified': true, 'avatar': 'S'},
    {'username': 'mert.can', 'points': 7200, 'flickCount': 144, 'verified': false, 'avatar': 'M'},
    {'username': 'deniz.k', 'points': 5600, 'flickCount': 112, 'verified': false, 'avatar': 'D'},
    {'username': 'ece.m', 'points': 4100, 'flickCount': 82, 'verified': true, 'avatar': 'E'},
    {'username': 'can.t', 'points': 3300, 'flickCount': 66, 'verified': false, 'avatar': 'C'},
    {'username': 'zeynep.a', 'points': 2700, 'flickCount': 54, 'verified': false, 'avatar': 'Z'},
    {'username': 'burak.y', 'points': 2100, 'flickCount': 42, 'verified': false, 'avatar': 'B'},
    {'username': 'merve.d', 'points': 1600, 'flickCount': 32, 'verified': false, 'avatar': 'M'},
    {'username': 'kaan.s', 'points': 1200, 'flickCount': 24, 'verified': false, 'avatar': 'K'},
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadLeaderboards();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadLeaderboards() async {
    // Haftalık
    final weekly = await FirestoreService.getWeeklyLeaderboard();
    if (mounted) {
      setState(() {
        _weeklyData = weekly.isEmpty ? _demoWeekly : weekly;
        _loadingWeekly = false;
      });
    }

    // Tüm zamanlar
    final allTime = await FirestoreService.getAllTimeLeaderboard();
    if (mounted) {
      setState(() {
        _allTimeData = allTime.isEmpty ? _demoAllTime : allTime;
        _loadingAllTime = false;
      });
    }
  }

  String _formatPoints(int pts) {
    if (pts >= 1000) return '${(pts / 1000).toStringAsFixed(1)}K';
    return '$pts';
  }

  // Sıralama rengi
  Color _rankColor(int rank) {
    switch (rank) {
      case 1: return const Color(0xFFFFD700); // Altın
      case 2: return const Color(0xFFC0C0C0); // Gümüş
      case 3: return const Color(0xFFCD7F32); // Bronz
      default: return AppColors.textMuted;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: NestedScrollView(
        headerSliverBuilder: (_, __) => [
          _buildSliverAppBar(),
        ],
        body: TabBarView(
          controller: _tabController,
          children: [
            _buildLeaderboardTab(
              data: _weeklyData,
              loading: _loadingWeekly,
              isWeekly: true,
            ),
            _buildLeaderboardTab(
              data: _allTimeData,
              loading: _loadingAllTime,
              isWeekly: false,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSliverAppBar() {
    return SliverAppBar(
      backgroundColor: AppColors.background,
      expandedHeight: 160,
      floating: false,
      pinned: true,
      elevation: 0,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppColors.primary.withOpacity(0.25),
                AppColors.background,
              ],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [AppColors.primary, AppColors.primaryDark],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withOpacity(0.4),
                              blurRadius: 12,
                              spreadRadius: 0,
                            ),
                          ],
                        ),
                        child: const Icon(Icons.emoji_events_rounded, color: Colors.white, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Liderlik Tablosu',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.3,
                            ),
                          ),
                          Text(
                            'En çok XP kazanan oyuncular',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.5),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(44),
        child: Container(
          color: AppColors.background,
          child: TabBar(
            controller: _tabController,
            indicatorColor: AppColors.primary,
            indicatorWeight: 2,
            indicatorSize: TabBarIndicatorSize.label,
            labelColor: Colors.white,
            unselectedLabelColor: AppColors.textMuted,
            labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
            unselectedLabelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
            tabs: const [
              Tab(text: '🗓  Bu Hafta'),
              Tab(text: '🏆  Tüm Zamanlar'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLeaderboardTab({
    required List<Map<String, dynamic>> data,
    required bool loading,
    required bool isWeekly,
  }) {
    if (loading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary, strokeWidth: 2),
      );
    }

    return RefreshIndicator(
      color: AppColors.primary,
      backgroundColor: AppColors.card,
      onRefresh: _loadLeaderboards,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          // Haftalık bilgi banner
          if (isWeekly)
            SliverToBoxAdapter(child: _buildWeeklyBanner()),

          // Podyum (ilk 3)
          if (data.length >= 3)
            SliverToBoxAdapter(
              child: _buildPodium(data[0], data[1], data[2]),
            ),

          // Geri kalan liste (4+)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, i) {
                  final rank = i + 4;
                  final entry = data[i + 3];
                  return _buildListTile(rank, entry);
                },
                childCount: data.length > 3 ? data.length - 3 : 0,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyBanner() {
    // Haftanın bitiş zamanı — Pazar 23:59
    final now = DateTime.now();
    final daysUntilSunday = 7 - now.weekday;
    final endOfWeek = DateTime(now.year, now.month, now.day + daysUntilSunday, 23, 59, 59);
    final diff = endOfWeek.difference(now);
    final hours = diff.inHours;
    final minutes = diff.inMinutes % 60;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: LinearGradient(
          colors: [
            AppColors.primary.withOpacity(0.12),
            AppColors.xpGold.withOpacity(0.08),
          ],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        border: Border.all(color: AppColors.primary.withOpacity(0.25)),
      ),
      child: Row(
        children: [
          const Icon(Icons.timer_outlined, color: AppColors.primary, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Haftalık Sıralama',
                  style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700),
                ),
                Text(
                  'Sıfırlanmasına $hours sa $minutes dk kaldı',
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: AppColors.xpGold.withOpacity(0.15),
              border: Border.all(color: AppColors.xpGold.withOpacity(0.4)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('⚡', style: const TextStyle(fontSize: 11)),
                const SizedBox(width: 3),
                Text(
                  'XP Kazan',
                  style: TextStyle(
                    color: AppColors.xpGold,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPodium(
    Map<String, dynamic> first,
    Map<String, dynamic> second,
    Map<String, dynamic> third,
  ) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.primary.withOpacity(0.08),
            AppColors.card.withOpacity(0.4),
          ],
        ),
        border: Border.all(color: AppColors.border.withOpacity(0.6)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // 2. sıra (sol)
          Expanded(child: _buildPodiumItem(2, second, height: 90)),
          // 1. sıra (orta - en yüksek)
          Expanded(child: _buildPodiumItem(1, first, height: 120)),
          // 3. sıra (sağ)
          Expanded(child: _buildPodiumItem(3, third, height: 70)),
        ],
      ),
    );
  }

  Widget _buildPodiumItem(int rank, Map<String, dynamic> data, {required double height}) {
    final color = _rankColor(rank);
    final levelInfo = XpService.getLevelInfo((data['points'] as int?) ?? 0);
    final username = data['username'] ?? '';
    final avatar = data['avatar'] as String? ?? (username.isNotEmpty ? username[0].toUpperCase() : 'U');

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Emoji crown
        if (rank == 1)
          const Text('👑', style: TextStyle(fontSize: 22)),

        const SizedBox(height: 4),

        // Avatar
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: rank == 1 ? 68 : 54,
              height: rank == 1 ? 68 : 54,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [color.withOpacity(0.9), color.withOpacity(0.5)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                border: Border.all(color: color, width: rank == 1 ? 2.5 : 2),
                boxShadow: [
                  BoxShadow(
                    color: color.withOpacity(0.35),
                    blurRadius: rank == 1 ? 16 : 10,
                    spreadRadius: 0,
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  avatar.toUpperCase(),
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: rank == 1 ? 24 : 18,
                  ),
                ),
              ),
            ),
            // Level badge
            Positioned(
              bottom: -4,
              right: -4,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: AppColors.card,
                  border: Border.all(color: color.withOpacity(0.6)),
                ),
                child: Text(
                  'Lv.${levelInfo.level}',
                  style: TextStyle(
                    color: color,
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 8),

        // Username
        Text(
          '@${username.length > 8 ? '${username.substring(0, 7)}…' : username}',
          style: TextStyle(
            color: Colors.white,
            fontSize: rank == 1 ? 12 : 10,
            fontWeight: FontWeight.w700,
          ),
          textAlign: TextAlign.center,
        ),

        const SizedBox(height: 4),

        // XP
        Text(
          '${_formatPoints((data['points'] as int?) ?? 0)} XP',
          style: TextStyle(
            color: color,
            fontSize: rank == 1 ? 13 : 11,
            fontWeight: FontWeight.w800,
          ),
        ),

        const SizedBox(height: 8),

        // Podyum platformu
        Container(
          height: height,
          decoration: BoxDecoration(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(8),
              topRight: Radius.circular(8),
            ),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                color.withOpacity(0.25),
                color.withOpacity(0.08),
              ],
            ),
            border: Border.all(color: color.withOpacity(0.3)),
          ),
          child: Center(
            child: Text(
              '$rank',
              style: TextStyle(
                color: color,
                fontSize: 28,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildListTile(int rank, Map<String, dynamic> data) {
    final username = data['username'] ?? '';
    final points = (data['points'] as int?) ?? 0;
    final flickCount = (data['flickCount'] as int?) ?? 0;
    final avatar = data['avatar'] as String? ?? (username.isNotEmpty ? username[0].toUpperCase() : 'U');
    final verified = data['verified'] == true;
    final isMe = data['uid'] == _currentUid;
    final levelInfo = XpService.getLevelInfo(points);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: isMe ? AppColors.primary.withOpacity(0.08) : AppColors.card,
        border: Border.all(
          color: isMe ? AppColors.primary.withOpacity(0.35) : AppColors.border,
          width: isMe ? 1.5 : 1,
        ),
      ),
      child: Row(
        children: [
          // Sıra numarası
          SizedBox(
            width: 28,
            child: Text(
              '$rank',
              style: TextStyle(
                color: rank <= 10 ? Colors.white : AppColors.textMuted,
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(width: 10),

          // Avatar
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  AppColors.primary.withOpacity(0.8),
                  AppColors.primaryDark,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Center(
              child: Text(
                avatar.toUpperCase(),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Kullanıcı bilgisi
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        '@$username',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (verified) ...[
                      const SizedBox(width: 3),
                      const Icon(Icons.verified_rounded, color: AppColors.primary, size: 13),
                    ],
                    if (isMe) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          color: AppColors.primary.withOpacity(0.2),
                        ),
                        child: const Text('Sen', style: TextStyle(color: AppColors.primary, fontSize: 9, fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    Text(
                      '${levelInfo.emoji} ${levelInfo.title}',
                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '$flickCount görev',
                      style: const TextStyle(color: AppColors.textMuted, fontSize: 10),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // XP
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${_formatPoints(points)} XP',
                style: TextStyle(
                  color: AppColors.xpGold,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Lv.${levelInfo.level}',
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
