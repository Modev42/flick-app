import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/theme/app_colors.dart';
import '../../services/firestore_service.dart';
import '../../widgets/common/comment_bottom_sheet.dart';
import '../search_screen.dart';
import '../notifications/notifications_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  final PageController _pageController = PageController();
  late TabController _tabController;
  int _currentIndex = 0;
  List<Map<String, dynamic>> _feeds = [];
  bool _loading = true;
  final Map<String, bool> _liked = {};
  final String? _uid = FirebaseAuth.instance.currentUser?.uid;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadFeed();
  }

  void _loadFeed() async {
    try {
      final feed = await FirestoreService.getFeed()
          .timeout(const Duration(seconds: 5), onTimeout: () => []);
      if (!mounted) return;
      setState(() {
        _feeds = feed.isNotEmpty ? feed : _demoFeed();
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _feeds = _demoFeed();
        _loading = false;
      });
    }
  }

  List<Map<String, dynamic>> _demoFeed() {
    return [
      {
        'id': 'demo1',
        'username': 'ayse.demir',
        'avatar': 'A',
        'category': 'KOMEDİ',
        'task': '30 saniyede izleyiciyi güldür',
        'heartCount': 8420,
        'fireCount': 3201,
        'commentCount': 542,
        'verified': true,
        'timeAgo': '2 saat önce',
        'gradientStart': 0xFF3D1A6E,
        'gradientEnd': 0xFF1A0A3D,
      },
      {
        'id': 'demo2',
        'username': 'mert.can',
        'avatar': 'M',
        'category': 'SPOR',
        'task': '1 dakikada maksimum şınav çek',
        'heartCount': 5103,
        'fireCount': 4200,
        'commentCount': 318,
        'verified': false,
        'timeAgo': '4 saat önce',
        'gradientStart': 0xFF1A3D2E,
        'gradientEnd': 0xFF0A1F18,
      },
      {
        'id': 'demo3',
        'username': 'selin.y',
        'avatar': 'S',
        'category': 'MÜZİK',
        'task': 'Sesini kullanarak bir film müziği yap',
        'heartCount': 12300,
        'fireCount': 6700,
        'commentCount': 891,
        'verified': true,
        'timeAgo': '1 saat önce',
        'gradientStart': 0xFF3D1A3D,
        'gradientEnd': 0xFF1F0A1F,
      },
      {
        'id': 'demo4',
        'username': 'burak.t',
        'avatar': 'B',
        'category': 'YARATICILIK',
        'task': 'Elindeki malzemelerle sanat eseri yap',
        'heartCount': 3800,
        'fireCount': 2100,
        'commentCount': 210,
        'verified': false,
        'timeAgo': '6 saat önce',
        'gradientStart': 0xFF3D2E1A,
        'gradientEnd': 0xFF1F170A,
      },
    ];
  }

  String _formatNumber(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(child: CircularProgressIndicator(color: AppColors.primary)),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: TabBar(
          controller: _tabController,
          isScrollable: false,
          indicatorColor: Colors.white,
          indicatorWeight: 2,
          indicatorSize: TabBarIndicatorSize.label,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white38,
          labelStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          unselectedLabelStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w400),
          tabs: const [
            Tab(text: 'Takip Edilen'),
            Tab(text: 'Keşfet'),
          ],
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
      body: PageView.builder(
        controller: _pageController,
        scrollDirection: Axis.vertical,
        onPageChanged: (i) => setState(() => _currentIndex = i),
        itemCount: _feeds.length,
        itemBuilder: (context, index) => _buildFeedCard(_feeds[index], index),
      ),
    );
  }

  Widget _buildFeedCard(Map<String, dynamic> item, int index) {
    final startColor = Color(item['gradientStart'] ?? item['bgColor'] ?? 0xFF3D1A6E);
    final endColor = Color(item['gradientEnd'] ?? 0xFF08080F);
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [startColor, endColor],
        ),
      ),
      child: Stack(
        children: [
          // Placeholder — video buraya gelecek
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.15),
                    border: Border.all(color: Colors.white.withOpacity(0.3), width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 30,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 46),
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.4),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: Colors.white.withOpacity(0.15)),
                  ),
                  child: Text(
                    (item['category'] ?? '').toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 2.5,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Karartma alt
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            height: 300,
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [Colors.black, Colors.transparent],
                ),
              ),
            ),
          ),

          // Sağ aksiyonlar
          Positioned(
            right: 12,
            bottom: 100,
            child: Column(
              children: [
                _actionBtn(
                  icon: _liked['${index}_heart'] == true ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                  label: _formatNumber(item['heartCount'] ?? 0),
                  color: _liked['${index}_heart'] == true ? AppColors.heart : Colors.white,
                  onTap: () => setState(() => _liked['${index}_heart'] = !(_liked['${index}_heart'] ?? false)),
                ),
                const SizedBox(height: 20),
                _actionBtn(
                  icon: Icons.chat_bubble_outline_rounded,
                  label: _formatNumber(item['commentCount'] ?? 0),
                  color: Colors.white,
                  onTap: () => CommentBottomSheet.show(
                    context,
                    taskId: item['id'] ?? 'demo',
                    taskText: item['task'] ?? '',
                  ),
                ),
                const SizedBox(height: 20),
                _actionBtn(
                  icon: Icons.local_fire_department_rounded,
                  label: _formatNumber(item['fireCount'] ?? 0),
                  color: _liked['${index}_fire'] == true ? AppColors.fire : Colors.white,
                  onTap: () => setState(() => _liked['${index}_fire'] = !(_liked['${index}_fire'] ?? false)),
                ),
                const SizedBox(height: 20),
                _actionBtn(
                  icon: Icons.share_rounded,
                  label: 'Paylaş',
                  color: Colors.white,
                  onTap: () {},
                ),
              ],
            ),
          ),

          // Alt bilgi
          Positioned(
            left: 16,
            right: 80,
            bottom: 24,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Kullanıcı
                Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: AppColors.primary,
                      child: Text(
                        item['avatar'] ?? 'U',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '@${item['username'] ?? ''}',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14),
                    ),
                    if (item['verified'] == true) ...[
                      const SizedBox(width: 4),
                      const Icon(Icons.verified_rounded, color: AppColors.primary, size: 16),
                    ],
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white38),
                      ),
                      child: const Text('Takip Et', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                // Görev
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: Colors.black.withOpacity(0.5),
                    border: Border.all(color: AppColors.primary.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.bolt_rounded, color: AppColors.primary, size: 16),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          item['task'] ?? '',
                          style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  item['timeAgo'] ?? '',
                  style: const TextStyle(color: Colors.white38, fontSize: 11),
                ),
              ],
            ),
          ),

          // Sayfa göstergesi
          Positioned(
            right: 8,
            top: MediaQuery.of(context).size.height * 0.4,
            child: Column(
              children: List.generate(_feeds.length, (i) {
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.symmetric(vertical: 2),
                  width: 3,
                  height: _currentIndex == i ? 20 : 4,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(2),
                    color: _currentIndex == i ? AppColors.primary : Colors.white24,
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _actionBtn({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Icon(icon, color: color, size: 30),
          const SizedBox(height: 3),
          Text(
            label,
            style: TextStyle(
              color: color == Colors.white ? Colors.white : color,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}