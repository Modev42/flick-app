/// XP ve Seviye Sistemi
class XpService {
  static const int xpPerFlick = 50;

  static const List<_LevelTier> _tiers = [
    _LevelTier(level: 1, minXp: 0,    title: 'Başlangıç',  emoji: '🔥'),
    _LevelTier(level: 2, minXp: 500,  title: 'Aktif',      emoji: '⚡'),
    _LevelTier(level: 3, minXp: 1000, title: 'Yıldız',     emoji: '💎'),
    _LevelTier(level: 4, minXp: 2500, title: 'Elit',        emoji: '👑'),
    _LevelTier(level: 5, minXp: 5000, title: 'Efsane',     emoji: '🏆'),
  ];

  /// Verilen XP için seviye bilgisini döndür
  static LevelInfo getLevelInfo(int xp) {
    _LevelTier current = _tiers.first;
    _LevelTier? next;

    for (int i = 0; i < _tiers.length; i++) {
      if (xp >= _tiers[i].minXp) {
        current = _tiers[i];
        next = i + 1 < _tiers.length ? _tiers[i + 1] : null;
      }
    }

    if (next == null) {
      // Maksimum seviye
      return LevelInfo(
        level: current.level,
        title: current.title,
        emoji: current.emoji,
        currentXp: xp,
        progress: 1.0,
        nextLevelXp: xp,
        xpInCurrentLevel: xp - current.minXp,
        xpNeededForNext: 0,
      );
    }

    final xpInLevel = xp - current.minXp;
    final xpNeeded = next.minXp - current.minXp;
    final progress = (xpInLevel / xpNeeded).clamp(0.0, 1.0);

    return LevelInfo(
      level: current.level,
      title: current.title,
      emoji: current.emoji,
      currentXp: xp,
      progress: progress,
      nextLevelXp: next.minXp,
      xpInCurrentLevel: xpInLevel,
      xpNeededForNext: xpNeeded - xpInLevel,
    );
  }

  /// Bir sonraki seviyeye kaç XP kaldı
  static int xpToNextLevel(int currentXp) {
    return getLevelInfo(currentXp).xpNeededForNext;
  }
}

class _LevelTier {
  final int level;
  final int minXp;
  final String title;
  final String emoji;
  const _LevelTier({
    required this.level,
    required this.minXp,
    required this.title,
    required this.emoji,
  });
}

class LevelInfo {
  final int level;
  final String title;
  final String emoji;
  final int currentXp;
  final double progress;
  final int nextLevelXp;
  final int xpInCurrentLevel;
  final int xpNeededForNext;

  const LevelInfo({
    required this.level,
    required this.title,
    required this.emoji,
    required this.currentXp,
    required this.progress,
    required this.nextLevelXp,
    required this.xpInCurrentLevel,
    required this.xpNeededForNext,
  });
}
