import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../core/theme/app_colors.dart';
import '../services/firestore_service.dart';

class UserProfileScreen extends StatefulWidget {
  final String userId;
  final String username;
  const UserProfileScreen({super.key, required this.userId, required this.username});

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  Map<String, dynamic>? _userData;
  bool _loading = true;
  bool _isFollowing = false;
  bool _isBlocked = false;
  final String? _currentUid = FirebaseAuth.instance.currentUser?.uid;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final data = await FirestoreService.getUser(widget.userId);
    bool following = false, blocked = false;
    if (_currentUid != null) {
      following = await FirestoreService.isFollowing(fromUserId: _currentUid!, toUserId: widget.userId);
      blocked = await FirestoreService.isBlocked(fromUserId: _currentUid!, toUserId: widget.userId);
    }
    if (!mounted) return;
    setState(() {
      _userData = data;
      _isFollowing = following;
      _isBlocked = blocked;
      _loading = false;
    });
  }

  Future<void> _toggleFollow() async {
    if (_currentUid == null || _isBlocked) return;
    setState(() => _isFollowing = !_isFollowing);
    if (_isFollowing) {
      await FirestoreService.followUser(fromUserId: _currentUid!, toUserId: widget.userId);
    } else {
      await FirestoreService.unfollowUser(fromUserId: _currentUid!, toUserId: widget.userId);
    }
    final data = await FirestoreService.getUser(widget.userId);
    if (mounted) setState(() => _userData = data);
  }

  Future<void> _blockUser() async {
    if (_currentUid == null) return;
    final confirm = await _showConfirmDialog(
      title: 'Kullanıcıyı Engelle',
      body: '@${widget.username} kullanıcısını engellemek istediğine emin misin?\nBu kullanıcı seni göremez ve içeriklerine erişemez.',
      action: 'Engelle',
      actionColor: AppColors.error,
    );
    if (confirm != true) return;
    await FirestoreService.blockUser(fromUserId: _currentUid!, toUserId: widget.userId);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kullanıcı engellendi.'), backgroundColor: AppColors.card),
      );
      Navigator.pop(context);
    }
  }

  void _reportUser() => _showReportSheet(contentId: widget.userId, contentType: 'user');

  void _showReportSheet({required String contentId, required String contentType}) {
    final reasons = [
      'Spam veya reklam',
      'Nefret söylemi veya şiddet',
      'Cinsel içerik',
      'Taciz veya zorbalık',
      'Yanlış bilgi',
      'Diğer',
    ];
    String? _selectedReason;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.fromLTRB(20, 16, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Container(width: 36, height: 4, margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(2), color: AppColors.border))),
              const Text('Şikayet Et', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              const Text('Bu içerik neden sorunlu?', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
              const SizedBox(height: 16),
              ...reasons.map((r) => GestureDetector(
                onTap: () => setSheet(() => _selectedReason = r),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: _selectedReason == r ? AppColors.primary.withOpacity(0.12) : AppColors.background,
                    border: Border.all(color: _selectedReason == r ? AppColors.primary : AppColors.border),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _selectedReason == r ? Icons.radio_button_checked_rounded : Icons.radio_button_unchecked_rounded,
                        color: _selectedReason == r ? AppColors.primary : AppColors.textMuted,
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Text(r, style: TextStyle(
                        color: _selectedReason == r ? Colors.white : AppColors.textSecondary,
                        fontSize: 14,
                        fontWeight: _selectedReason == r ? FontWeight.w600 : FontWeight.w400,
                      )),
                    ],
                  ),
                ),
              )),
              const SizedBox(height: 12),
              GestureDetector(
                onTap: () async {
                  if (_selectedReason == null) return;
                  final uid = _currentUid;
                  if (uid == null) return;
                  await FirestoreService.reportContent(
                    reporterId: uid,
                    contentId: contentId,
                    contentType: contentType,
                    reason: _selectedReason!,
                  );
                  Navigator.pop(ctx);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Şikayetin alındı, inceleyeceğiz.'),
                        backgroundColor: AppColors.card,
                      ),
                    );
                  }
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: _selectedReason != null ? AppColors.error : AppColors.card,
                  ),
                  child: const Center(
                    child: Text('Şikayet Gönder', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<bool?> _showConfirmDialog({
    required String title,
    required String body,
    required String action,
    Color? actionColor,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        content: Text(body, style: const TextStyle(color: AppColors.textSecondary, fontSize: 14, height: 1.5)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Vazgeç', style: TextStyle(color: AppColors.textSecondary))),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(action, style: TextStyle(color: actionColor ?? AppColors.primary, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(child: CircularProgressIndicator(color: AppColors.primary, strokeWidth: 2)),
      );
    }

    final username = _userData?['username'] ?? widget.username;
    final avatar = username.isNotEmpty ? username[0].toUpperCase() : 'U';
    final isOwnProfile = _currentUid == widget.userId;
    final bio = _userData?['bio'] as String?;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // AppBar
          SliverAppBar(
            backgroundColor: AppColors.background,
            pinned: true,
            elevation: 0,
            leading: IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white, size: 20),
            ),
            title: Text('@$username', style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
            centerTitle: true,
            actions: [
              if (!isOwnProfile)
                IconButton(
                  onPressed: _showMoreSheet,
                  icon: const Icon(Icons.more_horiz_rounded, color: Colors.white, size: 26),
                ),
            ],
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Avatar + follow
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        width: 80, height: 80,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(colors: [AppColors.primary, AppColors.primaryDark]),
                          border: Border.all(color: AppColors.background, width: 3),
                        ),
                        child: Center(child: Text(avatar, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 30))),
                      ),
                      const Spacer(),
                      if (!isOwnProfile)
                        GestureDetector(
                          onTap: _toggleFollow,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              color: _isFollowing ? Colors.transparent : AppColors.primary,
                              border: Border.all(color: _isFollowing ? AppColors.border : AppColors.primary),
                            ),
                            child: Text(
                              _isFollowing ? 'Takip Ediliyor' : 'Takip Et',
                              style: TextStyle(
                                color: _isFollowing ? Colors.white : Colors.white,
                                fontSize: 14, fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),

                  const SizedBox(height: 14),
                  Text(username, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
                  Text('@$username', style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                  if (bio != null && bio.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(bio, style: const TextStyle(color: Colors.white70, fontSize: 14, height: 1.4)),
                  ],

                  const SizedBox(height: 20),

                  // Stats
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      color: AppColors.card, border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        _statItem('${_userData?['flickCount'] ?? 0}', 'Flick'),
                        _vDivider(),
                        _statItem('${_userData?['followerCount'] ?? 0}', 'Takipçi'),
                        _vDivider(),
                        _statItem('${_userData?['followingCount'] ?? 0}', 'Takip'),
                        _vDivider(),
                        _statItem('${_userData?['points'] ?? 0}', 'XP', color: AppColors.xpGold),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Flickler başlık
                  const Text('FLİCKLER', style: TextStyle(color: AppColors.textSecondary, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.5)),
                  const SizedBox(height: 16),

                  // Boş galeri
                  Center(
                    child: Column(
                      children: [
                        const SizedBox(height: 30),
                        Container(
                          width: 64, height: 64,
                          decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), color: AppColors.card, border: Border.all(color: AppColors.border)),
                          child: const Icon(Icons.bolt_rounded, color: AppColors.textMuted, size: 32),
                        ),
                        const SizedBox(height: 14),
                        const Text('Henüz flick yok', style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showMoreSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 36, height: 4, margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(2), color: AppColors.border)),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.flag_rounded, color: Colors.orange),
                title: const Text('Şikayet Et', style: TextStyle(color: Colors.white, fontSize: 15)),
                onTap: () { Navigator.pop(ctx); _reportUser(); },
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.block_rounded, color: AppColors.error),
                title: const Text('Engelle', style: TextStyle(color: AppColors.error, fontSize: 15, fontWeight: FontWeight.w600)),
                onTap: () { Navigator.pop(ctx); _blockUser(); },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statItem(String val, String label, {Color? color}) => Expanded(
    child: Column(
      children: [
        Text(val, style: TextStyle(color: color ?? Colors.white, fontSize: 17, fontWeight: FontWeight.w800)),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
      ],
    ),
  );

  Widget _vDivider() => Container(width: 1, height: 28, color: AppColors.border);
}