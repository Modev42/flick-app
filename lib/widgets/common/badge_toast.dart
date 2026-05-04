import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/theme/app_colors.dart';
import '../../services/badge_service.dart';

/// Rozet kazanıldığında ekranda beliren animasyonlu toast overlay
class BadgeToast {
  /// Rozet toast'unu göster
  static void show(BuildContext context, {required String badgeId}) {
    final def = BadgeService.getDefinition(badgeId);
    if (def == null) return;

    HapticFeedback.mediumImpact();

    final overlay = Overlay.of(context);
    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _BadgeToastOverlay(
        definition: def,
        onDone: () => entry.remove(),
      ),
    );
    overlay.insert(entry);
  }
}

class _BadgeToastOverlay extends StatefulWidget {
  final Map<String, dynamic> definition;
  final VoidCallback onDone;

  const _BadgeToastOverlay({
    required this.definition,
    required this.onDone,
  });

  @override
  State<_BadgeToastOverlay> createState() => _BadgeToastOverlayState();
}

class _BadgeToastOverlayState extends State<_BadgeToastOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _opacity;
  late Animation<double> _scale;
  late Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    _opacity = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 15),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.0), weight: 70),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: 15),
    ]).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));

    _scale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 0.7, end: 1.05)
            .chain(CurveTween(curve: Curves.elasticOut)),
        weight: 30,
      ),
      TweenSequenceItem(tween: Tween(begin: 1.05, end: 1.0), weight: 10),
      TweenSequenceItem(tween: ConstantTween(1.0), weight: 60),
    ]).animate(_ctrl);

    _slide = TweenSequence<Offset>([
      TweenSequenceItem(
        tween: Tween(begin: const Offset(0, -0.6), end: Offset.zero)
            .chain(CurveTween(curve: Curves.easeOutBack)),
        weight: 30,
      ),
      TweenSequenceItem(tween: ConstantTween(Offset.zero), weight: 70),
    ]).animate(_ctrl);

    _ctrl.forward().then((_) {
      Future.delayed(const Duration(milliseconds: 2200), () {
        if (mounted) {
          _ctrl.reverse().then((_) => widget.onDone());
        }
      });
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final def = widget.definition;
    final rarityColor = Color(BadgeService.rarityColor(def['rarity'] as String));
    final badgeColor = Color(def['color'] as int);

    return Positioned(
      top: MediaQuery.of(context).padding.top + 12,
      left: 20,
      right: 20,
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (_, child) => Opacity(
          opacity: _opacity.value,
          child: SlideTransition(
            position: _slide,
            child: ScaleTransition(scale: _scale, child: child),
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: _BadgeToastContent(
            def: def,
            badgeColor: badgeColor,
            rarityColor: rarityColor,
          ),
        ),
      ),
    );
  }
}

class _BadgeToastContent extends StatefulWidget {
  final Map<String, dynamic> def;
  final Color badgeColor;
  final Color rarityColor;

  const _BadgeToastContent({
    required this.def,
    required this.badgeColor,
    required this.rarityColor,
  });

  @override
  State<_BadgeToastContent> createState() => _BadgeToastContentState();
}

class _BadgeToastContentState extends State<_BadgeToastContent>
    with SingleTickerProviderStateMixin {
  late AnimationController _shimmerCtrl;

  @override
  void initState() {
    super.initState();
    _shimmerCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
  }

  @override
  void dispose() {
    _shimmerCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final def = widget.def;
    final badgeColor = widget.badgeColor;
    final rarityColor = widget.rarityColor;
    final rarity = def['rarity'] as String;

    return AnimatedBuilder(
      animation: _shimmerCtrl,
      builder: (_, child) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                const Color(0xFF1A1A1A),
                Color.lerp(
                  const Color(0xFF111111),
                  badgeColor.withOpacity(0.15),
                  0.6,
                )!,
              ],
            ),
            border: Border.all(
              color: badgeColor.withOpacity(0.6),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: badgeColor.withOpacity(0.3),
                blurRadius: 20,
                spreadRadius: 2,
              ),
              BoxShadow(
                color: rarityColor.withOpacity(0.15),
                blurRadius: 40,
                spreadRadius: -4,
              ),
            ],
          ),
          child: child,
        );
      },
      child: Row(
        children: [
          // Rozet ikonu
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  badgeColor.withOpacity(0.3),
                  badgeColor.withOpacity(0.08),
                ],
              ),
              border: Border.all(
                color: badgeColor.withOpacity(0.7),
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: badgeColor.withOpacity(0.4),
                  blurRadius: 12,
                  spreadRadius: 0,
                ),
              ],
            ),
            child: Center(
              child: Icon(
                def['icon'] as IconData,
                color: badgeColor,
                size: 26,
              ),
            ),
          ),

          const SizedBox(width: 14),

          // Metin
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(6),
                        color: rarityColor.withOpacity(0.15),
                        border: Border.all(
                          color: rarityColor.withOpacity(0.5),
                          width: 0.8,
                        ),
                      ),
                      child: Text(
                        BadgeService.rarityLabel(rarity).toUpperCase(),
                        style: TextStyle(
                          color: rarityColor,
                          fontSize: 8,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'YENİ ROZET!',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.4),
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  def['name'] as String,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    shadows: [
                      Shadow(
                        color: badgeColor.withOpacity(0.6),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                ),
                Text(
                  def['description'] as String,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.55),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          // Konfeti işareti
          Icon(Icons.celebration_rounded, color: AppColors.xpGold, size: 24),
        ],
      ),
    );
  }
}
