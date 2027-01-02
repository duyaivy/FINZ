import 'package:finz_mobile/core/config.dart';
import 'package:finz_mobile/demo/achievements/achievements_screen.dart';
import 'package:finz_mobile/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('native achievements, XP calculator, badges and leaderboard', (
    tester,
  ) async {
    final session = createSession(
      ApiConfig(baseUrl: 'http://10.0.2.2:8080', mock: true),
    );
    await tester.pumpWidget(FinzApp(session: session, initialRoute: '/demo'));
    await tester.pumpAndSettle();
    await binding.convertFlutterSurfaceToImage();
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Thêm'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Thành tích'));
    await tester.pumpAndSettle();
    expect(find.byType(AchievementsScreen), findsOneWidget);
    await binding.takeScreenshot('issue-94-android-trophy');

    await tester.tap(find.byKey(const Key('achievements-how-xp')));
    await tester.pumpAndSettle();
    expect(
      find.text('5 XP đầu tiên + 10 XP khi làm lại = 15 XP'),
      findsOneWidget,
    );
    await binding.takeScreenshot('issue-94-android-xp');

    final firstSlider = find.byKey(const Key('achievements-first-slider'));
    await tester.ensureVisible(firstSlider);
    tester.widget<Slider>(firstSlider).onChanged!(3);
    await tester.pumpAndSettle();
    expect(
      find.text('10 XP đầu tiên + 5 XP khi làm lại = 15 XP'),
      findsOneWidget,
    );

    await tester.ensureVisible(find.byKey(const Key('achievements-badge-1')));
    await tester.tap(find.byKey(const Key('achievements-badge-1')));
    await tester.pumpAndSettle();
    expect(find.text('✓ Đã nhận'), findsOneWidget);

    await tester.ensureVisible(
      find.byKey(const Key('achievements-rank-toggle')),
    );
    await tester.tap(find.byKey(const Key('achievements-rank-toggle')));
    await tester.pumpAndSettle();
    expect(find.text('1　Khánh An'), findsOneWidget);
    await binding.takeScreenshot('issue-94-android-expanded');

    await tester.ensureVisible(find.byKey(const Key('achievements-continue')));
    await tester.tap(find.byKey(const Key('achievements-continue')));
    await tester.pumpAndSettle();
    expect(find.text('Chào Dung!'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    session.dispose();
  });
}
