import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../core/theme/app_colors.dart';
import '../services/firestore_service.dart';
import 'user_profile_screen.dart';

class SearchScreen extends StatefulWidget {
  final String? initialQuery;
  const SearchScreen({super.key, this.initialQuery});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _searchCtrl = TextEditingController();
  List<Map<String, dynamic>> _users = [];
  List<Map<String, dynamic>> _tasks = [];
  bool _loading = false;
  String _query = '';
  final String? _currentUid = FirebaseAuth.instance.currentUser?.uid;
  final Map<String, bool> _followingMap = {};

  final List<Map<String, dynamic>> _categories = [
    {'icon': Icons.sentiment_very_satisfied_rounded, 'label': 'Komedi'},
    {'icon': Icons.palette_rounded, 'label': 'Yaratıcılık'},
    {'icon': Icons.music_note_rounded, 'label': 'Müzik'},
    {'icon': Icons.fitness_center_rounded, 'label': 'Spor'},
    {'icon': Icons.restaurant_rounded, 'label': 'Yemek'},
    {'icon': Icons.psychology_rounded, 'label': 'Zeka'},
    {'icon': Icons.theater_comedy_rounded, 'label': 'Performans'},
    {'icon': Icons.public_rounded, 'label': 'Sosyal'},
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    if (widget.initialQuery != null && widget.initialQuery!.isNotEmpty) {
      _searchCtrl.text = widget.initialQuery!;
      _search(widget.initialQuery!);
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _search(String query) async {
    if (query.isEmpty) {
      setState(() { _users = []; _tasks = []; _query = ''; });
      return;
    }
    setState(() { _loading = true; _query = query; });
    final users = await FirestoreService.searchUsers(query);
    final tasks = await FirestoreService.searchTasks(query);
    setState(() { _users = users; _tasks = tasks; _loading = false; });
  }

  void _toggleFollow(String userId) async {
    if (_currentUid == null || _currentUid == userId) return;
    final isFollowing = _followingMap[userId] ?? false;
    setState(() => _followingMap[userId] = !isFollowing);
    if (isFollowing) {
      await FirestoreService.unfollowUser(fromUserId: _currentUid!, toUserId: userId);
    } else {
      await FirestoreService.followUser(fromUserId: _currentUid!, toUserId: userId);
    }
  }

  void _checkFollowing(String userId) async {
    if (_currentUid == null) return;
    final isFollowing = await FirestoreService.isFollowing(fromUserId: _currentUid!, toUserId: userId);
    setState(() => _followingMap[userId] = isFollowing);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white, size: 20),
        ),
        title: Container(
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.border),
          ),
          child: TextField(
            controller: _searchCtrl,
            autofocus: true,
            style: const TextStyle(color: Colors.white, fontSize: 14),
            onChanged: _search,
            decoration: InputDecoration(
              hintText: 'Kullanıcı veya görev ara...',
              hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 14),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding: const EdgeInsets.only(bottom: 12),
              prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textMuted, size: 20),
              suffixIcon: _query.isNotEmpty
                  ? GestureDetector(
                      onTap: () { _searchCtrl.clear(); _search(''); },
                      child: const Icon(Icons.close_rounded, color: AppColors.textMuted, size: 18),
                    )
                  : null,
            ),
          ),
        ),
        bottom: _query.isNotEmpty
            ? TabBar(
                controller: _tabController,
                indicatorColor: AppColors.primary,
                indicatorWeight: 2,
                labelColor: Colors.white,
                unselectedLabelColor: AppColors.textMuted,
                labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                tabs: [
                  Tab(text: 'Kullanıcılar (${_users.length})'),
                  Tab(text: 'Görevler (${_tasks.length})'),
                ],
              )
            : null,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : _query.isEmpty
              ? _buildInitialState()
              : _users.isEmpty && _tasks.isEmpty
                  ? _buildNotFound()
                  : TabBarView(
                      controller: _tabController,
                      children: [
                        _buildUsersList(),
                        _buildTasksList(),
                      ],
                    ),
    );
  }

  Widget _buildInitialState() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Kategoriler', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 14),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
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
                onTap: () => _search(cat['label']),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: LinearGradient(
                      colors: [AppColors.card, AppColors.card2],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    border: Border.all(color: AppColors.border),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(cat['icon'] as IconData, color: AppColors.primary, size: 28),
                      const SizedBox(height: 8),
                      Text(cat['label'], style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildNotFound() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(18), color: AppColors.card, border: Border.all(color: AppColors.border)),
            child: const Icon(Icons.search_off_rounded, color: AppColors.textMuted, size: 36),
          ),
          const SizedBox(height: 16),
          Text('"$_query" için sonuç bulunamadı', style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          const Text('Farklı bir arama dene', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildUsersList() {
    if (_users.isEmpty) {
      return const Center(child: Text('Kullanıcı bulunamadı', style: TextStyle(color: AppColors.textSecondary)));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _users.length,
      itemBuilder: (context, i) {
        final user = _users[i];
        final userId = user['id'] ?? '';
        final username = user['username'] ?? '';
        final avatar = username.isNotEmpty ? username[0].toUpperCase() : 'U';
        final isFollowing = _followingMap[userId] ?? false;

        if (!_followingMap.containsKey(userId)) _checkFollowing(userId);

        return GestureDetector(
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => UserProfileScreen(userId: userId, username: username))),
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
                CircleAvatar(
                  radius: 22,
                  backgroundColor: AppColors.primary,
                  child: Text(avatar, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text('@$username', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14)),
                          const SizedBox(width: 4),
                          const Icon(Icons.verified_rounded, color: AppColors.primary, size: 14),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${user['flickCount'] ?? 0} görev · ${user['followerCount'] ?? 0} takipçi',
                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () => _toggleFollow(userId),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      color: isFollowing ? AppColors.primary.withOpacity(0.15) : AppColors.primary,
                      border: isFollowing ? Border.all(color: AppColors.primary) : null,
                    ),
                    child: Text(
                      isFollowing ? 'Takiptesin' : 'Takip Et',
                      style: TextStyle(
                        color: isFollowing ? AppColors.primary : Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTasksList() {
    if (_tasks.isEmpty) {
      return const Center(child: Text('Görev bulunamadı', style: TextStyle(color: AppColors.textSecondary)));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _tasks.length,
      itemBuilder: (context, i) {
        final task = _tasks[i];
        return Container(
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
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: AppColors.primary.withOpacity(0.15),
                ),
                child: const Icon(Icons.bolt_rounded, color: AppColors.primary, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task['category'] ?? '',
                      style: const TextStyle(color: AppColors.primary, fontSize: 10, fontWeight: FontWeight.w600, letterSpacing: 1),
                    ),
                    const SizedBox(height: 4),
                    Text(task['text'] ?? '', style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600, height: 1.3)),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        const Icon(Icons.people_outline_rounded, color: AppColors.textMuted, size: 12),
                        const SizedBox(width: 4),
                        Text('${task['completionCount'] ?? 0} kez yapıldı', style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted, size: 20),
            ],
          ),
        );
      },
    );
  }
}