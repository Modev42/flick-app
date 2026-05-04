import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../services/xp_service.dart';

/// Kullanıcı seviyesini gösteren badge widget'ı
class LevelBadge extends StatelessWidget {
  final int xp;
  final bool compact;

  const LevelBadge({super.key, required this.xp, this.compact = false});

  @override
  Widget build(BuildContext context) {
    final info = XpService.getLevelInfo(xp);

    if (compact) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            colors: [
              AppColors.xpGold.withOpacity(0.2),
              AppColors.primary.withOpacity(0.2),
            ],
          ),
          border: Border.all(
            color: AppColors.xpGold.withOpacity(0.5),
            width: 0.8,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(info.emoji, style: const TextStyle(fontSize: 11)),
            const SizedBox(width: 4),
            Text(
              'Lv.${info.level}',
              style: TextStyle(
                color: AppColors.xpGold,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: LinearGradient(
          colors: [
            AppColors.xpGold.withOpacity(0.12),
            AppColors.primary.withOpacity(0.12),
          ],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        border: Border.all(
          color: AppColors.xpGold.withOpacity(0.4),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(info.emoji, style: const TextStyle(fontSize: 18)),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Seviye ${info.level} · ${info.title}',
                style: TextStyle(
                  color: AppColors.xpGold,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '${info.currentXp} XP',
                style: const TextStyle(
                  color: Colors.white54,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// XP ilerleme çubuğu
class XpProgressBar extends StatelessWidget {
  final int xp;

  const XpProgressBar({super.key, required this.xp});

  @override
  Widget build(BuildContext context) {
    final info = XpService.getLevelInfo(xp);
    final isMaxLevel = info.xpNeededForNext == 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Text(info.emoji, style: const TextStyle(fontSize: 14)),
                const SizedBox(width: 6),
                Text(
                  'Seviye ${info.level} — ${info.title}',
                  style: TextStyle(
                    color: AppColors.xpGold,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            Text(
              isMaxLevel ? 'MAX' : '${info.xpInCurrentLevel}/${info.xpInCurrentLevel + info.xpNeededForNext} XP',
              style: const TextStyle(
                color: Colors.white38,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: Stack(
            children: [
              // Arka plan
              Container(
                height: 6,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              // İlerleme
              AnimatedFractionallySizedBox(
                duration: const Duration(milliseconds: 800),
                curve: Curves.easeOutCubic,
                widthFactor: isMaxLevel ? 1.0 : info.progress,
                child: Container(
                  height: 6,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                    gradient: LinearGradient(
                      colors: [AppColors.xpGold, AppColors.primary],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.xpGold.withOpacity(0.4),
                        blurRadius: 6,
                        spreadRadius: 0,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        if (!isMaxLevel) ...[
          const SizedBox(height: 4),
          Text(
            'Bir sonraki seviye için ${info.xpNeededForNext} XP daha',
            style: const TextStyle(color: Colors.white30, fontSize: 10),
          ),
        ],
      ],
    );
  }
}
