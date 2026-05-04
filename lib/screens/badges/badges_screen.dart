import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/theme/app_colors.dart';
import '../../services/badge_service.dart';

class BadgesScreen extends StatefulWidget {
  final List<String> earnedBadgeIds;

  const BadgesScreen({super.key, required this.earnedBadgeIds});

  @override
  State<BadgesScreen> createState() => _BadgesScreenState();
}

class _BadgesScreenState extends State<BadgesScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _fadeCtrl;
  late Animation<double> _fadeAnim;
  String _selectedCategory = 'all';
  final String? _uid = FirebaseAuth.instance.currentUser?.uid;
  late List<String> _earned;

  final List<Map<String, dynamic>> _categories = [
    {'id': 'all', 'label': 'Tümü', 'icon': Icons.grid_view_rounded},
    {'id': 'starter', 'label': 'Başlangıç', 'icon': Icons.rocket_launch_rounded},
    {'id': 'activity', 'label': 'Aktivite', 'icon': Icons.bolt_rounded},
    {'id': 'social', 'label': 'Sosyal', 'icon': Icons.groups_rounded},
    {'id': 'xp', 'label': 'XP', 'icon': Icons.diamond_rounded},
    {'id': 'special', 'label': 'Özel', 'icon': Icons.star_rounded},
  ];

  @override
  void initState() {
    super.initState();
    _earned = List.from(widget.earnedBadgeIds);
    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
    _fadeCtrl.forward();
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> get _filteredBadges {
    if (_selectedCategory == 'all') return BadgeService.allBadges;
    return BadgeService.allBadges
        .where((b) => b['category'] == _selectedCategory)
        .toList();
  }

  int get _earnedCount => _earned.length;
  int get _totalCount => BadgeService.allBadges.length;
  double get _progress => _totalCount > 0 ? _earnedCount / _totalCount : 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: FadeTransition(
        opacity: _fadeAnim,
        child: NestedScrollView(
          headerSliverBuilder: (_, __) => [_buildSliverAppBar()],
          body: Column(
            children: [
              _buildCategoryFilter(),
              Expanded(child: _buildGrid()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSliverAppBar() {
    return SliverAppBar(
      backgroundColor: AppColors.background,
      expandedHeight: 190,
      pinned: true,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      leading: GestureDetector(
        onTap: () => Navigator.pop(context),
        child: Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.card,
            border: Border.all(color: AppColors.border),
          ),
          child: const Icon(Icons.arrow_back_ios_new_rounded,
              color: Colors.white, size: 16),
        ),
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppColors.primary.withOpacity(0.2),
                AppColors.background,
              ],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 56, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Başlık
                  Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                            colors: [Color(0xFFFFD700), Color(0xFFFFA500)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFFFD700).withOpacity(0.4),
                              blurRadius: 14,
                            ),
                          ],
                        ),
                        child: const Center(
                          child: Icon(Icons.workspace_premium_rounded, size: 26, color: Colors.white),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Başarım Rozetleri',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.3,
                            ),
                          ),
                          Text(
                            '$_earnedCount / $_totalCount rozet kazanıldı',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.45),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Genel progress bar
                  Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Tamamlanma',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.5),
                              fontSize: 11,
                            ),
                          ),
                          Text(
                            '%${(_progress * 100).toInt()}',
                            style: const TextStyle(
                              color: Color(0xFFFFD700),
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: Stack(
                          children: [
                            Container(
                              height: 6,
                              color: Colors.white.withOpacity(0.06),
                            ),
                            AnimatedFractionallySizedBox(
                              duration: const Duration(milliseconds: 800),
                              curve: Curves.easeOutCubic,
                              widthFactor: _progress,
                              child: Container(
                                height: 6,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(6),
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFFFFD700),
                                      AppColors.primary
                                    ],
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFFFFD700)
                                          .withOpacity(0.5),
                                      blurRadius: 6,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryFilter() {
    return SizedBox(
      height: 42,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        itemCount: _categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (ctx, i) {
          final cat = _categories[i];
          final isSelected = _selectedCategory == cat['id'];
          return GestureDetector(
            onTap: () {
              HapticFeedback.selectionClick();
              setState(() => _selectedCategory = cat['id']!);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: isSelected
                    ? const LinearGradient(
                        colors: [AppColors.primary, AppColors.primaryDark],
                      )
                    : null,
                color: isSelected ? null : AppColors.card,
                border: Border.all(
                  color: isSelected
                      ? AppColors.primary
                      : AppColors.border,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: AppColors.primary.withOpacity(0.4),
                          blurRadius: 8,
                        )
                      ]
                    : [],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    cat['icon'] as IconData,
                    size: 15,
                    color: isSelected ? Colors.white : AppColors.textMuted,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    cat['label'] as String,
                    style: TextStyle(
                      color: isSelected ? Colors.white : AppColors.textMuted,
                      fontSize: 12,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildGrid() {
    final badges = _filteredBadges;

    if (badges.isEmpty) {
      return Center(
        child: Text(
          'Bu kategoride rozet yok',
          style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 14),
        ),
      );
    }

    // Kazanılmış önce, sonra kilitli
    final earned = badges.where((b) => _earned.contains(b['id'])).toList();
    final locked = badges.where((b) => !_earned.contains(b['id'])).toList();
    final sorted = [...earned, ...locked];

    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.78,
      ),
      itemCount: sorted.length,
      itemBuilder: (ctx, i) {
        final badge = sorted[i];
        final isEarned = _earned.contains(badge['id']);
        return _BadgeCard(
          definition: badge,
          isEarned: isEarned,
          onTap: () => _showBadgeDetail(badge, isEarned),
        );
      },
    );
  }

  void _showBadgeDetail(Map<String, dynamic> def, bool isEarned) {
    HapticFeedback.lightImpact();
    final badgeColor = Color(def['color'] as int);
    final rarity = def['rarity'] as String;
    final rarityColor = Color(BadgeService.rarityColor(rarity));

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => Container(
        margin: const EdgeInsets.fromLTRB(12, 0, 12, 24),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFF1A1A1A),
              Color.lerp(
                const Color(0xFF111111),
                badgeColor.withOpacity(0.15),
                isEarned ? 0.8 : 0.2,
              )!,
            ],
          ),
          border: Border.all(
            color: isEarned
                ? badgeColor.withOpacity(0.5)
                : AppColors.border,
            width: 1.5,
          ),
          boxShadow: isEarned
              ? [
                  BoxShadow(
                    color: badgeColor.withOpacity(0.2),
                    blurRadius: 30,
                    spreadRadius: 2,
                  )
                ]
              : [],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(2),
                color: Colors.white.withOpacity(0.15),
              ),
            ),

            const SizedBox(height: 24),

            // Büyük rozet ikonu
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: isEarned
                    ? RadialGradient(
                        colors: [
                          badgeColor.withOpacity(0.35),
                          badgeColor.withOpacity(0.08),
                        ],
                      )
                    : null,
                color: isEarned ? null : AppColors.card,
                border: Border.all(
                  color: isEarned
                      ? badgeColor.withOpacity(0.8)
                      : AppColors.border,
                  width: 2.5,
                ),
                boxShadow: isEarned
                    ? [
                        BoxShadow(
                          color: badgeColor.withOpacity(0.5),
                          blurRadius: 24,
                          spreadRadius: 2,
                        )
                      ]
                    : [],
              ),
              child: Center(
                child: Icon(
                  def['icon'] as IconData,
                  size: 48,
                  color: isEarned ? badgeColor : Colors.grey.withOpacity(0.4),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Nadir chip
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: rarityColor.withOpacity(0.12),
                border: Border.all(color: rarityColor.withOpacity(0.4)),
              ),
              child: Text(
                BadgeService.rarityLabel(rarity).toUpperCase(),
                style: TextStyle(
                  color: rarityColor,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1,
                ),
              ),
            ),

            const SizedBox(height: 12),

            // İsim
            Text(
              def['name'] as String,
              style: TextStyle(
                color: isEarned ? Colors.white : Colors.white38,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),

            const SizedBox(height: 8),

            // Açıklama
            Text(
              def['description'] as String,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withOpacity(0.5),
                fontSize: 14,
                height: 1.5,
              ),
            ),

            const SizedBox(height: 16),

            // Kategori
            Text(
              'Kategori: ${BadgeService.categoryLabel(def['category'] as String)}',
              style: TextStyle(
                color: Colors.white.withOpacity(0.25),
                fontSize: 11,
              ),
            ),

            const SizedBox(height: 8),

            // Durum chip
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                color: isEarned
                    ? AppColors.success.withOpacity(0.12)
                    : AppColors.card,
                border: Border.all(
                  color: isEarned
                      ? AppColors.success.withOpacity(0.4)
                      : AppColors.border,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isEarned ? Icons.check_circle_rounded : Icons.lock_rounded,
                    color: isEarned ? AppColors.success : AppColors.textMuted,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    isEarned ? 'Kazanıldı!' : 'Henüz kazanılmadı',
                    style: TextStyle(
                      color: isEarned ? AppColors.success : AppColors.textMuted,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

/// ─── Tek Rozet Kartı ─────────────────────────────────────────────────────
class _BadgeCard extends StatelessWidget {
  final Map<String, dynamic> definition;
  final bool isEarned;
  final VoidCallback onTap;

  const _BadgeCard({
    required this.definition,
    required this.isEarned,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final badgeColor = Color(definition['color'] as int);
    final rarity = definition['rarity'] as String;
    final rarityColor = Color(BadgeService.rarityColor(rarity));

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: isEarned
              ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    badgeColor.withOpacity(0.12),
                    const Color(0xFF111111),
                  ],
                )
              : null,
          color: isEarned ? null : AppColors.card,
          border: Border.all(
            color: isEarned
                ? badgeColor.withOpacity(0.35)
                : AppColors.border,
            width: isEarned ? 1.5 : 1,
          ),
          boxShadow: isEarned
              ? [
                  BoxShadow(
                    color: badgeColor.withOpacity(0.15),
                    blurRadius: 12,
                    spreadRadius: 0,
                  ),
                ]
              : [],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // İkon container
              Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: isEarned
                          ? RadialGradient(
                              colors: [
                                badgeColor.withOpacity(0.25),
                                badgeColor.withOpacity(0.05),
                              ],
                            )
                          : null,
                      color: isEarned ? null : Colors.white.withOpacity(0.04),
                      border: Border.all(
                        color: isEarned
                            ? badgeColor.withOpacity(0.5)
                            : Colors.white12,
                        width: 1.5,
                      ),
                    ),
                    child: Center(
                      child: Icon(
                        definition['icon'] as IconData,
                        size: 28,
                        color: isEarned ? badgeColor : Colors.white30,
                      ),
                    ),
                  ),

                  // Kilit ikonu (kilitli ise)
                  if (!isEarned)
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        width: 18,
                        height: 18,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.background,
                          border: Border.all(color: AppColors.border),
                        ),
                        child: const Icon(
                          Icons.lock_rounded,
                          color: AppColors.textMuted,
                          size: 10,
                        ),
                      ),
                    ),

                  // Nadir rozet için parıltı
                  if (isEarned &&
                      (rarity == 'legendary' || rarity == 'epic'))
                    Positioned(
                      top: 0,
                      right: 0,
                      child: Container(
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: rarityColor,
                          boxShadow: [
                            BoxShadow(
                              color: rarityColor.withOpacity(0.6),
                              blurRadius: 6,
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),

              const SizedBox(height: 8),

              // İsim
              Text(
                definition['name'] as String,
                style: TextStyle(
                  color: isEarned ? Colors.white : Colors.white30,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),

              const SizedBox(height: 3),

              // Nadir chip
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6),
                  color: rarityColor.withOpacity(isEarned ? 0.15 : 0.05),
                  border: Border.all(
                    color: rarityColor.withOpacity(isEarned ? 0.4 : 0.15),
                    width: 0.7,
                  ),
                ),
                child: Text(
                  BadgeService.rarityLabel(rarity),
                  style: TextStyle(
                    color: rarityColor.withOpacity(isEarned ? 1 : 0.4),
                    fontSize: 8.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
