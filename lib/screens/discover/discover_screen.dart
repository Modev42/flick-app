import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../services/firestore_service.dart';
import '../search_screen.dart';
import '../leaderboard/leaderboard_screen.dart';

class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  int _seconds = 47, _minutes = 32, _hours = 14;
  List<Map<String, dynamic>> _tasks = [];
  bool _loading = true;

  final List<Map<String, dynamic>> _categories = [
    {'icon': Icons.sentiment_very_satisfied_rounded, 'label': 'Komedi', 'count': '18.2K'},
    {'icon': Icons.palette_rounded, 'label': 'Yaratıcılık', 'count': '9.4K'},
    {'icon': Icons.music_note_rounded, 'label': 'Müzik', 'count': '11.1K'},
    {'icon': Icons.fitness_center_rounded, 'label': 'Spor', 'count': '7.8K'},
    {'icon': Icons.restaurant_rounded, 'label': 'Yemek', 'count': '5.3K'},
    {'icon': Icons.psychology_rounded, 'label': 'Zeka', 'count': '4.1K'},
    {'icon': Icons.theater_comedy_rounded, 'label': 'Performans', 'count': '6.7K'},
    {'icon': Icons.public_rounded, 'label': 'Sosyal', 'count': '3.9K'},
  ];

  final List<Map<String, dynamic>> _trending = [
    {'username': 'ayse.demir', 'task': '30 saniyede izleyiciyi güldür', 'category': 'Komedi', 'votes': 8420, 'verified': true},
    {'username': 'mert.can', 'task': '1 dakikada maksimum şınav çek', 'category': 'Spor', 'votes': 5103, 'verified': false},
    {'username': 'selin.y', 'task': 'Sesini kullanarak film müziği yap', 'category': 'Müzik', 'votes': 12300, 'verified': true},
  ];

  @override
  void initState() {
    super.initState();
    _loadTasks();
    _startCountdown();
  }

  void _loadTasks() async {
    final tasks = await FirestoreService.getTasks();
    setState(() {
      _tasks = tasks;
      _loading = false;
    });
  }

  void _startCountdown() {
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 1));
      if (!mounted) return false;
      setState(() {
        _seconds--;
        if (_seconds < 0) { _seconds = 59; _minutes--; }
        if (_minutes < 0) { _minutes = 59; _hours--; }
        if (_hours < 0) { _hours = 23; _minutes = 59; _seconds = 59; }
      });
      return true;
    });
  }

  String _pad(int n) => n.toString().padLeft(2, '0');

  String _formatNumber(int n) {
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text(
          'Keşfet',
          style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SearchScreen()),
            ),
            icon: const Icon(Icons.search_rounded, color: Colors.white, size: 26),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 80),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Günlük görev banner
                  _buildDailyChallenge(),

                  const SizedBox(height: 16),

                  // Liderlik tablosu tanıtım
                  _buildLeaderboardTeaser(),

                  const SizedBox(height: 24),

                  // Kategoriler
                  _buildSectionTitle('Kategoriler'),
                  const SizedBox(height: 12),
                  _buildCategories(),

                  const SizedBox(height: 24),

                  // Trending
                  _buildSectionTitle('Öne Çıkanlar'),
                  const SizedBox(height: 12),
                  _buildTrending(),
                ],
              ),
            ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _buildLeaderboardTeaser() {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const LeaderboardScreen()),
      ),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [
              const Color(0xFFFFD700).withOpacity(0.10),
              AppColors.primary.withOpacity(0.10),
            ],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          border: Border.all(color: const Color(0xFFFFD700).withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [const Color(0xFFFFD700), AppColors.primary],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFFD700).withOpacity(0.3),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: const Center(
                child: Icon(Icons.emoji_events_rounded, color: Colors.white, size: 24),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Liderlik Tablosu',
                    style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w800),
                  ),
                  Text(
                    'Bu haftanın en iyileri belli oldu!',
                    style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 11),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: const Color(0xFFFFD700).withOpacity(0.15),
                border: Border.all(color: const Color(0xFFFFD700).withOpacity(0.4)),
              ),
              child: const Text(
                'Gör →',
                style: TextStyle(
                  color: Color(0xFFFFD700),
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDailyChallenge() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: AppColors.primary.withOpacity(0.15),
        border: Border.all(color: AppColors.primary.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: AppColors.primary,
                ),
                child: const Text(
                  'Günün Görevi',
                  style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700),
                ),
              ),
              const Spacer(),
              // Geri sayım
              Row(
                children: [
                  const Icon(Icons.timer_outlined, color: AppColors.primary, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    '${_pad(_hours)}:${_pad(_minutes)}:${_pad(_seconds)}',
                    style: const TextStyle(color: AppColors.primary, fontSize: 13, fontWeight: FontWeight.w700, fontFamily: 'monospace'),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'En yaratıcı kahvaltını göster!',
            style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700, height: 1.3),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.people_outline_rounded, color: AppColors.textSecondary, size: 16),
              const SizedBox(width: 4),
              const Text('31.4K katılımcı', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
              const Spacer(),
              GestureDetector(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: AppColors.primary,
                  ),
                  child: const Text('Katıl', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCategories() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 0.85,
      ),
      itemCount: _categories.length,
      itemBuilder: (context, i) {
        final cat = _categories[i];
        return GestureDetector(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => SearchScreen(initialQuery: cat['label']),
            ),
          ),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: AppColors.card,
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(cat['icon'] as IconData, color: AppColors.primary, size: 26),
                const SizedBox(height: 6),
                Text(cat['label'], style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(cat['count'], style: const TextStyle(color: AppColors.textSecondary, fontSize: 9)),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTrending() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: _trending.map((item) {
          return GestureDetector(
            onTap: () {
              // Gelecekte trending göreve tıklanma aksiyonu
            },
            child: Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                color: AppColors.card,
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: AppColors.primary.withOpacity(0.15),
                  ),
                  child: const Icon(Icons.play_circle_outline_rounded, color: AppColors.primary, size: 28),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text('@${item['username']}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13)),
                          if (item['verified'] == true) ...[
                            const SizedBox(width: 4),
                            const Icon(Icons.verified_rounded, color: AppColors.primary, size: 14),
                          ],
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(item['task'], style: const TextStyle(color: AppColors.textSecondary, fontSize: 12), maxLines: 1, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 5),
                      Row(
                        children: [
                          const Icon(Icons.favorite_rounded, color: AppColors.heart, size: 13),
                          const SizedBox(width: 3),
                          Text(_formatNumber(item['votes']), style: const TextStyle(color: AppColors.textSecondary, fontSize: 11, fontWeight: FontWeight.w600)),
                          const SizedBox(width: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              color: AppColors.primary.withOpacity(0.15),
                            ),
                            child: Text(item['category'], style: const TextStyle(color: AppColors.primary, fontSize: 10, fontWeight: FontWeight.w600)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted, size: 22),
              ],
            ),
          ),
          );
        }).toList(),
      ),
    );
  }
}