import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/theme/app_colors.dart';
import '../../services/firestore_service.dart';
import '../../services/auth_service.dart';
import '../../services/xp_service.dart';
import '../auth/login_screen.dart';
import 'edit_profile_screen.dart';
import '../leaderboard/leaderboard_screen.dart';
import '../badges/badges_screen.dart';
import '../../services/badge_service.dart';


class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  Map<String, dynamic>? _userData;
  bool _loading = true;
  bool _linkCopied = false;
  int _userXp = 0;
  List<String> _earnedBadgeIds = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadUser();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadUser() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final data = await FirestoreService.getUser(uid);
    final xp = (data?['points'] ?? 0) as int;
    final badges = await BadgeService.getEarnedBadgeIds(uid);
    if (!mounted) return;
    setState(() {
      _userData = data;
      _userXp = xp;
      _earnedBadgeIds = badges;
      _loading = false;
    });
  }

  void _copyLink() {
    final link = _userData?['flickLink'] ?? 'flick.app/kullanici';
    Clipboard.setData(ClipboardData(text: link));
    setState(() => _linkCopied = true);
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _linkCopied = false);
    });
  }

  void _openEdit() {
    if (_userData == null) return;
    Navigator.push(context, MaterialPageRoute(
      builder: (_) => EditProfileScreen(userData: _userData!, onSaved: _loadUser),
    ));
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(child: CircularProgressIndicator(color: AppColors.primary, strokeWidth: 2)),
      );
    }

    final username = _userData?['username'] ?? 'kullanici';
    final photoUrl = _userData?['photoUrl'] as String?;
    final displayName = (_userData?['displayName'] as String?)?.isNotEmpty == true
        ? _userData!['displayName'] as String
        : username;
    final bio = (_userData?['bio'] as String?)?.isNotEmpty == true
        ? _userData!['bio'] as String
        : null;
    final avatar = username.isNotEmpty ? username[0].toUpperCase() : 'U';
    final levelInfo = XpService.getLevelInfo(_userXp);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        title: Text('@$username',
            style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: _showSettingsSheet,
            icon: const Icon(Icons.more_horiz_rounded, color: Colors.white, size: 26),
          ),
        ],
      ),
      body: Column(
        children: [
          // ── Scrollable header + tab content ─────────────────────
          Expanded(
            child: NestedScrollView(
              headerSliverBuilder: (ctx, _) => [
                SliverToBoxAdapter(
                  child: _buildHeader(username, avatar, photoUrl, displayName, bio, levelInfo),
                ),
                SliverToBoxAdapter(child: _buildStatRow()),
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _TabBarDelegate(
                    TabBar(
                      controller: _tabController,
                      indicatorColor: AppColors.primary,
                      indicatorWeight: 2,
                      labelColor: Colors.white,
                      unselectedLabelColor: AppColors.textMuted,
                      labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                      dividerColor: AppColors.border,
                      tabs: const [Tab(text: 'Flickler'), Tab(text: 'Rozetler')],
                    ),
                  ),
                ),
              ],
              body: TabBarView(
                controller: _tabController,
                children: [_buildFlicksTab(), _buildBadgesTab()],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Header ────────────────────────────────────────────────────────
  Widget _buildHeader(String username, String avatar, String? photoUrl,
      String displayName, String? bio, LevelInfo levelInfo) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Avatar row
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // Avatar
              GestureDetector(
                onTap: _openEdit,
                child: Stack(children: [
                  Container(
                    width: 86, height: 86,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: AppColors.primaryGradient,
                      border: Border.all(color: AppColors.background, width: 3),
                    ),
                    child: ClipOval(child: _avatarContent(photoUrl, avatar)),
                  ),
                  Positioned(
                    bottom: 2, right: 2,
                    child: Container(
                      width: 24, height: 24,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle, color: AppColors.primary,
                        border: Border.all(color: AppColors.background, width: 2),
                      ),
                      child: const Icon(Icons.add_rounded, color: Colors.white, size: 14),
                    ),
                  ),
                ]),
              ),
              const Spacer(),
              // Butonlar
              _headerBtn('Profili Düzenle', _openEdit, filled: true),
            ],
          ),

          const SizedBox(height: 14),

          // İsim + Seviye
          Row(children: [
            Text(displayName,
                style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: AppColors.primaryGradient,
              ),
              child: Text('Sv.${levelInfo.level}',
                  style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800)),
            ),
          ]),

          Text('@$username', style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),

          if (bio != null) ...[
            const SizedBox(height: 8),
            Text(bio, style: const TextStyle(color: Colors.white70, fontSize: 14, height: 1.4)),
          ],

          const SizedBox(height: 14),

          // XP Bar
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('${levelInfo.emoji} ${levelInfo.title}',
                style: const TextStyle(color: AppColors.xpGold, fontSize: 12, fontWeight: FontWeight.w700)),
            Text('$_userXp XP', style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
          ]),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: levelInfo.progress.clamp(0.0, 1.0),
              backgroundColor: AppColors.card2,
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.xpGold),
              minHeight: 5,
            ),
          ),

          const SizedBox(height: 14),

          // Hızlı linkler
          Row(children: [
            Expanded(
              child: GestureDetector(
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const LeaderboardScreen())),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: const Color(0xFFFFD700).withOpacity(0.08),
                    border: Border.all(color: const Color(0xFFFFD700).withOpacity(0.3)),
                  ),
                  child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(Icons.emoji_events_rounded, color: Color(0xFFFFD700), size: 16),
                    SizedBox(width: 6),
                    Text('Liderlik', style: TextStyle(color: Color(0xFFFFD700), fontSize: 12, fontWeight: FontWeight.w700)),
                  ]),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: GestureDetector(
                onTap: _copyLink,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: _linkCopied ? AppColors.primary.withOpacity(0.12) : AppColors.card,
                    border: Border.all(color: _linkCopied ? AppColors.primary : AppColors.border),
                  ),
                  child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(_linkCopied ? Icons.check_rounded : Icons.link_rounded,
                        color: _linkCopied ? AppColors.primary : AppColors.textSecondary, size: 16),
                    const SizedBox(width: 6),
                    Text(_linkCopied ? 'Kopyalandı!' : 'Profil Linki',
                        style: TextStyle(
                            color: _linkCopied ? AppColors.primary : AppColors.textSecondary,
                            fontSize: 12, fontWeight: FontWeight.w700)),
                  ]),
                ),
              ),
            ),
          ]),

          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _headerBtn(String label, VoidCallback onTap, {required bool filled}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          gradient: filled ? AppColors.primaryGradient : null,
          color: filled ? null : Colors.transparent,
          border: Border.all(color: filled ? AppColors.primary : AppColors.border),
        ),
        child: Text(label,
            style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700)),
      ),
    );
  }

  Widget _buildStatRow() {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 4, 20, 0),
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: AppColors.card,
        border: Border.all(color: AppColors.border),
      ),
      child: Row(children: [
        _statItem('${_userData?['flickCount'] ?? 0}', 'Flick'),
        _vDiv(),
        _statItem('${_userData?['followerCount'] ?? 0}', 'Takipçi'),
        _vDiv(),
        _statItem('${_userData?['followingCount'] ?? 0}', 'Takip'),
        _vDiv(),
        _statItem('${_earnedBadgeIds.length}', 'Rozet', color: AppColors.xpGold),
      ]),
    );
  }

  Widget _statItem(String val, String label, {Color? color}) => Expanded(
    child: Column(children: [
      Text(val, style: TextStyle(color: color ?? Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
      const SizedBox(height: 2),
      Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
    ]),
  );

  Widget _vDiv() => Container(width: 1, height: 30, color: AppColors.border);

  Widget _buildFlicksTab() {
    return Center(
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Container(
          width: 64, height: 64,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: AppColors.card, border: Border.all(color: AppColors.border),
          ),
          child: const Icon(Icons.bolt_rounded, color: AppColors.textMuted, size: 32),
        ),
        const SizedBox(height: 16),
        const Text('Henüz flick yok',
            style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        const Text('Bir görevi tamamla ve yükle!',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
      ]),
    );
  }

  Widget _buildBadgesTab() {
    final allBadges = BadgeService.allBadges;

    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 20),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 0.82,
      ),
      itemCount: allBadges.length,
      itemBuilder: (ctx, i) {
        final def = allBadges[i];
        final isEarned = _earnedBadgeIds.contains(def['id']);
        final color = Color(def['color'] as int);

        return GestureDetector(
          onTap: () => _showBadgeDetail(def, isEarned),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: isEarned
                  ? color.withOpacity(0.12)
                  : AppColors.card,
              border: Border.all(
                color: isEarned ? color.withOpacity(0.4) : AppColors.border,
                width: isEarned ? 1.5 : 1,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Icon(
                      def['icon'] as IconData,
                      color: isEarned ? color : AppColors.textMuted.withOpacity(0.35),
                      size: 26,
                    ),
                    if (!isEarned)
                      Positioned(
                        bottom: -2, right: -4,
                        child: Container(
                          width: 14, height: 14,
                          decoration: BoxDecoration(
                            color: AppColors.card2,
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.border, width: 1),
                          ),
                          child: const Icon(Icons.lock_rounded, color: AppColors.textMuted, size: 8),
                        ),
                      ),
                    if (isEarned)
                      Positioned(
                        bottom: -2, right: -4,
                        child: Container(
                          width: 14, height: 14,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.background, width: 1),
                          ),
                          child: const Icon(Icons.check_rounded, color: Colors.white, size: 8),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  def['name'] as String,
                  style: TextStyle(
                    color: isEarned ? Colors.white : AppColors.textMuted,
                    fontSize: 9,
                    fontWeight: isEarned ? FontWeight.w700 : FontWeight.w400,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showBadgeDetail(Map<String, dynamic> def, bool isEarned) {
    final color = Color(def['color'] as int);
    final rarity = def['rarity'] as String;
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Drag handle
            Container(
              width: 36, height: 4, margin: const EdgeInsets.only(bottom: 24),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(2), color: AppColors.border),
            ),

            // İkon dairesi
            Container(
              width: 80, height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isEarned ? color.withOpacity(0.15) : AppColors.card2,
                border: Border.all(
                  color: isEarned ? color.withOpacity(0.5) : AppColors.border,
                  width: 2,
                ),
              ),
              child: Icon(
                def['icon'] as IconData,
                color: isEarned ? color : AppColors.textMuted,
                size: 38,
              ),
            ),

            const SizedBox(height: 16),

            // Rozet adı
            Text(
              def['name'] as String,
              style: TextStyle(
                color: isEarned ? Colors.white : AppColors.textSecondary,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),

            const SizedBox(height: 6),

            // Nadir etiketi
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: Color(BadgeService.rarityColor(rarity)).withOpacity(0.15),
                border: Border.all(
                  color: Color(BadgeService.rarityColor(rarity)).withOpacity(0.5)),
              ),
              child: Text(
                BadgeService.rarityLabel(rarity),
                style: TextStyle(
                  color: Color(BadgeService.rarityColor(rarity)),
                  fontSize: 11, fontWeight: FontWeight.w700,
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Durum satırı
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: AppColors.card2,
                border: Border.all(color: AppColors.border),
              ),
              child: Row(children: [
                Icon(
                  isEarned ? Icons.check_circle_rounded : Icons.lock_outline_rounded,
                  color: isEarned ? AppColors.success : AppColors.textMuted,
                  size: 18,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isEarned ? '✅ Kazanıldı' : '🔒 Henüz Kazanılmadı',
                        style: TextStyle(
                          color: isEarned ? AppColors.success : AppColors.textSecondary,
                          fontSize: 13, fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        def['description'] as String,
                        style: const TextStyle(
                          color: AppColors.textSecondary, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ]),
            ),

            const SizedBox(height: 12),

            // Kategori
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Icon(Icons.category_outlined, color: AppColors.textMuted, size: 13),
              const SizedBox(width: 4),
              Text(
                BadgeService.categoryLabel(def['category'] as String),
                style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
              ),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _avatarContent(String? photoUrl, String letter) {
    if (photoUrl != null && photoUrl.isNotEmpty) {
      return CachedNetworkImage(
        imageUrl: photoUrl, width: 86, height: 86, fit: BoxFit.cover,
        placeholder: (_, __) => _letterWidget(letter),
        errorWidget: (_, __, ___) => _letterWidget(letter),
      );
    }
    return _letterWidget(letter);
  }

  Widget _letterWidget(String letter) => Center(
    child: Text(letter,
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 34)),
  );

  // ── Settings sheet ────────────────────────────────────────────────
  void _showSettingsSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36, height: 4, margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(2), color: AppColors.border),
              ),
              _sheetTile(Icons.person_outline_rounded, 'Profili Düzenle', _openEdit),
              _sheetTile(Icons.emoji_events_rounded, 'Liderlik Tablosu', () {
                Navigator.pop(ctx);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const LeaderboardScreen()));
              }, color: const Color(0xFFFFD700)),
              _sheetTile(Icons.block_rounded, 'Engellenenler', () {
                Navigator.pop(ctx);
                _showBlockedSheet();
              }, color: Colors.orange),
              const Divider(color: AppColors.border, height: 24),
              _sheetTile(Icons.logout_rounded, 'Çıkış Yap', () async {
                Navigator.pop(ctx);
                await AuthService.logout();
                if (mounted) {
                  Navigator.pushReplacement(
                      context, MaterialPageRoute(builder: (_) => const LoginScreen()));
                }
              }, color: AppColors.error),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sheetTile(IconData icon, String label, VoidCallback onTap, {Color? color}) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: color ?? Colors.white, size: 22),
      title: Text(label,
          style: TextStyle(color: color ?? Colors.white, fontSize: 15, fontWeight: FontWeight.w500)),
      trailing: Icon(Icons.chevron_right_rounded, color: color ?? AppColors.textMuted, size: 20),
      onTap: onTap,
    );
  }

  void _showBlockedSheet() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final blocked = await FirestoreService.getBlockedUsers(uid);
    if (!mounted) return;
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36, height: 4, margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(2), color: AppColors.border),
              ),
              const Text('Engellenen Kullanıcılar',
                  style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700)),
              const SizedBox(height: 16),
              if (blocked.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Text('Engellenmiş kimse yok.',
                        style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
                  ),
                )
              else
                ...blocked.map((b) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(b['userId'],
                      style: const TextStyle(color: Colors.white, fontSize: 14)),
                  trailing: TextButton(
                    onPressed: () async {
                      await FirestoreService.unblockUser(fromUserId: uid, toUserId: b['userId']);
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
                    child: const Text('Kaldır',
                        style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700)),
                  ),
                )),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Tab bar pinned delegate ───────────────────────────────────────────
class _TabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;
  const _TabBarDelegate(this.tabBar);

  @override
  Widget build(BuildContext ctx, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: AppColors.background,
      child: tabBar,
    );
  }

  @override
  double get maxExtent => tabBar.preferredSize.height;
  @override
  double get minExtent => tabBar.preferredSize.height;
  @override
  bool shouldRebuild(covariant _TabBarDelegate old) => false;
}