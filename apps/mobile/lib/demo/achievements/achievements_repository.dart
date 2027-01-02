import 'dart:math' as math;

/// Immutable achievements fixture. An API adapter can implement this boundary later.
abstract interface class AchievementsRepository {
  AchievementsData load();
  XpCalculation calculateXp({
    required int firstCorrect,
    required int retryCorrect,
  });
}

class AchievementsData {
  const AchievementsData({
    required this.xp,
    required this.streakDays,
    required this.rank,
    required this.badges,
    required this.leaderboard,
  });

  final int xp;
  final int streakDays;
  final int rank;
  final List<AchievementBadge> badges;
  final List<LeaderboardEntry> leaderboard;
}

class AchievementBadge {
  const AchievementBadge({
    required this.id,
    required this.medalLabel,
    required this.title,
    required this.subtitle,
    required this.detail,
    this.purple = false,
  });

  final int id;
  final String medalLabel;
  final String title;
  final String subtitle;
  final String detail;
  final bool purple;
}

class LeaderboardEntry {
  const LeaderboardEntry({
    required this.rank,
    required this.name,
    required this.xp,
  });

  final int rank;
  final String name;
  final int xp;
}

class XpCalculation {
  const XpCalculation({
    required this.firstCorrect,
    required this.retryCorrect,
    required this.firstXp,
    required this.retryXp,
    required this.totalXp,
  });

  final int firstCorrect;
  final int retryCorrect;
  final int firstXp;
  final int retryXp;
  final int totalXp;

  String get summary =>
      '$firstXp XP đầu tiên + $retryXp XP khi làm lại = $totalXp XP';
}

class MockAchievementsRepository implements AchievementsRepository {
  const MockAchievementsRepository();

  static const _fixture = AchievementsData(
    xp: 120,
    streakDays: 3,
    rank: 3,
    badges: [
      AchievementBadge(
        id: 1,
        medalLabel: '1',
        title: 'Khởi đầu',
        subtitle: 'Hoàn thành 1 bài',
        detail: 'Bạn đã hoàn thành bài học đầu tiên. Huy hiệu chỉ cấp một lần và không cộng thêm XP.',
      ),
      AchievementBadge(
        id: 3,
        medalLabel: '3',
        title: 'Bộ ba chăm chỉ',
        subtitle: 'Hoàn thành 3 bài',
        detail: 'Bạn đã hoàn thành 3 bài khác nhau. Học lại cùng một bài không tăng số bài. Huy hiệu chỉ cấp một lần và không cộng thêm XP.',
        purple: true,
      ),
    ],
    leaderboard: [
      LeaderboardEntry(rank: 1, name: 'Khánh An', xp: 180),
      LeaderboardEntry(rank: 2, name: 'Ngọc Vy', xp: 150),
      LeaderboardEntry(rank: 3, name: 'Dung · Bạn', xp: 120),
    ],
  );

  @override
  AchievementsData load() => _fixture;

  int _milestoneXp(int correct) =>
      5 + (correct >= 3 ? 5 : 0) + (correct >= 4 ? 5 : 0);

  @override
  XpCalculation calculateXp({
    required int firstCorrect,
    required int retryCorrect,
  }) {
    final first = firstCorrect.clamp(0, 5);
    final retry = retryCorrect.clamp(0, 5);
    final start = _milestoneXp(first);
    final end = _milestoneXp(math.max(first, retry));
    return XpCalculation(
      firstCorrect: first,
      retryCorrect: retry,
      firstXp: start,
      retryXp: end - start,
      totalXp: end,
    );
  }
}
