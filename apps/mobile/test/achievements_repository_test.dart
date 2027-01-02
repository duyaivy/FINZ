import 'package:finz_mobile/demo/achievements/achievements_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const repository = MockAchievementsRepository();

  test('loads original prototype fixture without game XP', () {
    final data = repository.load();
    expect(data.xp, 120);
    expect(data.streakDays, 3);
    expect(data.rank, 3);
    expect(data.badges.length, 2);
    expect(data.badges[0].title, 'Khởi đầu');
    expect(data.badges[0].detail, contains('không cộng thêm XP'));
    expect(data.badges[1].title, 'Bộ ba chăm chỉ');
    expect(data.badges[1].detail, contains('Học lại cùng một bài'));
    expect(data.leaderboard.length, 3);
    expect(data.leaderboard[0].name, 'Khánh An');
    expect(data.leaderboard[0].xp, 180);
    expect(data.leaderboard[1].name, 'Ngọc Vy');
    expect(data.leaderboard[1].xp, 150);
    expect(data.leaderboard[2].name, 'Dung · Bạn');
    expect(data.leaderboard[2].xp, 120);
  });

  test('calculates XP milestones matching JS calcA formula', () {
    // Default prototype sliders: first=2, retry=4 -> 5 + 10 = 15
    final sample = repository.calculateXp(firstCorrect: 2, retryCorrect: 4);
    expect(sample.firstXp, 5);
    expect(sample.retryXp, 10);
    expect(sample.totalXp, 15);
    expect(sample.summary, '5 XP đầu tiên + 10 XP khi làm lại = 15 XP');

    // 0/5 still earns completion milestone (+5 XP)
    final zero = repository.calculateXp(firstCorrect: 0, retryCorrect: 0);
    expect(zero.firstXp, 5);
    expect(zero.retryXp, 0);
    expect(zero.totalXp, 5);

    // 3/5 earns 60% milestone (+10 XP); 4/5 earns 80% milestone (+15 XP)
    final sixtyToEighty = repository.calculateXp(
      firstCorrect: 3,
      retryCorrect: 4,
    );
    expect(sixtyToEighty.firstXp, 10);
    expect(sixtyToEighty.retryXp, 5);
    expect(sixtyToEighty.totalXp, 15);

    // Lower retry score never reduces XP
    final lowerRetry = repository.calculateXp(firstCorrect: 4, retryCorrect: 1);
    expect(lowerRetry.firstXp, 15);
    expect(lowerRetry.retryXp, 0);
    expect(lowerRetry.totalXp, 15);
    expect(lowerRetry.summary, '15 XP đầu tiên + 0 XP khi làm lại = 15 XP');

    // Out-of-range inputs are clamped to 0..5
    final clamped = repository.calculateXp(firstCorrect: -2, retryCorrect: 9);
    expect(clamped.firstCorrect, 0);
    expect(clamped.retryCorrect, 5);
    expect(clamped.totalXp, 15);
  });
}
