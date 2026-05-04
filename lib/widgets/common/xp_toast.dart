import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

/// Görev tamamlanınca ekranda beliren animasyonlu XP toast'u
class XpToast extends StatefulWidget {
  final int xpAmount;

  const XpToast({super.key, required this.xpAmount});

  /// Toast'u ekranda göster
  static void show(BuildContext context, {int xpAmount = 50}) {
    final overlay = Overlay.of(context);
    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _XpToastOverlay(
        xpAmount: xpAmount,
        onDone: () => entry.remove(),
      ),
    );
    overlay.insert(entry);
  }

  @override
  State<XpToast> createState() => _XpToastState();
}

class _XpToastState extends State<XpToast> {
  @override
  Widget build(BuildContext context) {
    return _XpToastContent(xpAmount: widget.xpAmount);
  }
}

class _XpToastOverlay extends StatefulWidget {
  final int xpAmount;
  final VoidCallback onDone;

  const _XpToastOverlay({required this.xpAmount, required this.onDone});

  @override
  State<_XpToastOverlay> createState() => _XpToastOverlayState();
}

class _XpToastOverlayState extends State<_XpToastOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _opacity;
  late Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _opacity = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 20),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.0), weight: 60),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: 20),
    ]).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));

    _slide = TweenSequence<Offset>([
      TweenSequenceItem(
        tween: Tween(begin: const Offset(0, 0.5), end: Offset.zero)
            .chain(CurveTween(curve: Curves.elasticOut)),
        weight: 30,
      ),
      TweenSequenceItem(tween: ConstantTween(Offset.zero), weight: 70),
    ]).animate(_ctrl);

    _ctrl.forward().then((_) {
      Future.delayed(const Duration(milliseconds: 1200), () {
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
    return Positioned(
      bottom: 110,
      left: 0,
      right: 0,
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (_, child) => Opacity(
          opacity: _opacity.value,
          child: SlideTransition(position: _slide, child: child),
        ),
        child: _XpToastContent(xpAmount: widget.xpAmount),
      ),
    );
  }
}

class _XpToastContent extends StatelessWidget {
  final int xpAmount;
  const _XpToastContent({required this.xpAmount});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(40),
          gradient: const LinearGradient(
            colors: [Color(0xFF2A1A00), Color(0xFF1A0033)],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          border: Border.all(
            color: AppColors.xpGold.withOpacity(0.6),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.xpGold.withOpacity(0.25),
              blurRadius: 20,
              spreadRadius: 2,
            ),
            BoxShadow(
              color: AppColors.primary.withOpacity(0.2),
              blurRadius: 30,
              spreadRadius: -2,
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Altın yıldız ikonu
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.xpGold.withOpacity(0.15),
                border: Border.all(color: AppColors.xpGold.withOpacity(0.5)),
              ),
              child: const Center(
                child: Text('⚡', style: TextStyle(fontSize: 15)),
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '+$xpAmount XP Kazandın!',
                  style: TextStyle(
                    color: AppColors.xpGold,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.3,
                    shadows: [
                      Shadow(
                        color: AppColors.xpGold.withOpacity(0.6),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                ),
                const Text(
                  'Görev tamamlandı! 🎉',
                  style: TextStyle(
                    color: Colors.white54,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
