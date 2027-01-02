import 'package:finz_mobile/demo/achievements/achievements_screen.dart';
import 'package:finz_mobile/main.dart';
import 'package:finz_mobile/shell/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'widget_test.dart' show mockSession;

void main() {
  Future<void> openDemo(
    WidgetTester tester, {
    Size size = const Size(390, 844),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final session = mockSession();
    addTearDown(session.dispose);
    await tester.pumpWidget(FinzApp(session: session, initialRoute: '/demo'));
    await tester.pumpAndSettle();
  }

  Future<void> openFromMenu(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Thêm'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Thành tích'));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'More menu opens native achievements screen with prototype copy',
    (t) async {
      await openDemo(t);
      await openFromMenu(t);
      expect(find.byType(AchievementsScreen), findsOneWidget);
      expect(find.text('Điểm kinh nghiệm'), findsOneWidget);
      expect(find.text('120 XP'), findsOneWidget);
      expect(find.text('3 ngày liên tiếp'), findsOneWidget);
      expect(find.text('2 / 2'), findsOneWidget);
      expect(find.text('Khởi đầu'), findsOneWidget);
      expect(find.text('Bộ ba chăm chỉ'), findsOneWidget);
      expect(find.text('Hạng 3　›'), findsOneWidget);
      expect(find.text('Dữ liệu minh họa'), findsOneWidget);
      // Secondary panels start collapsed
      expect(find.text('Mỗi bài tối đa 15 XP'), findsNothing);
      expect(find.text('✓ Đã nhận'), findsNothing);
      expect(find.text('1　Khánh An'), findsNothing);
    },
  );

  testWidgets('XP calculator updates without mutating total 120 XP', (t) async {
    await openDemo(t);
    await openFromMenu(t);
    final handle = t.ensureSemantics();
    await t.tap(find.byKey(const Key('achievements-how-xp')));
    await t.pumpAndSettle();
    expect(find.text('Mỗi bài tối đa 15 XP'), findsOneWidget);
    expect(
      find.text('5 XP đầu tiên + 10 XP khi làm lại = 15 XP'),
      findsOneWidget,
    );
    expect(find.textContaining('Chơi Tổ Ong không cộng XP.'), findsOneWidget);

    final firstSlider = find.byKey(const Key('achievements-first-slider'));
    final retrySlider = find.byKey(const Key('achievements-retry-slider'));
    await t.ensureVisible(firstSlider);
    t.widget<Slider>(firstSlider).onChanged!(1);
    await t.pumpAndSettle();
    expect(find.text('1/5'), findsOneWidget);
    await t.ensureVisible(retrySlider);
    t.widget<Slider>(retrySlider).onChanged!(3);
    await t.pumpAndSettle();
    expect(find.text('3/5'), findsOneWidget);
    expect(
      find.text('5 XP đầu tiên + 5 XP khi làm lại = 10 XP'),
      findsOneWidget,
    );
    await t.ensureVisible(firstSlider);
    t.widget<Slider>(firstSlider).onChanged!(4);
    await t.pumpAndSettle();
    expect(
      find.text('15 XP đầu tiên + 0 XP khi làm lại = 15 XP'),
      findsOneWidget,
    );
    // Total XP stays 120 XP
    expect(find.text('120 XP'), findsOneWidget);

    // Collapse toggles closed
    await t.ensureVisible(find.byKey(const Key('achievements-how-xp')));
    await t.tap(find.byKey(const Key('achievements-how-xp')));
    await t.pumpAndSettle();
    expect(find.text('Mỗi bài tối đa 15 XP'), findsNothing);
    handle.dispose();
  });

  testWidgets('badges toggle and switch detail; leaderboard toggles', (
    t,
  ) async {
    await openDemo(t);
    await openFromMenu(t);
    await t.ensureVisible(find.byKey(const Key('achievements-badge-1')));
    await t.tap(find.byKey(const Key('achievements-badge-1')));
    await t.pumpAndSettle();
    expect(find.text('✓ Đã nhận'), findsOneWidget);
    expect(find.textContaining('bài học đầu tiên'), findsOneWidget);

    // Switch to badge 3
    await t.tap(find.byKey(const Key('achievements-badge-3')));
    await t.pumpAndSettle();
    expect(find.textContaining('3 bài khác nhau'), findsOneWidget);

    // Tap active badge 3 again to close
    await t.tap(find.byKey(const Key('achievements-badge-3')));
    await t.pumpAndSettle();
    expect(find.text('✓ Đã nhận'), findsNothing);

    // Toggle leaderboard
    await t.ensureVisible(find.byKey(const Key('achievements-rank-toggle')));
    await t.tap(find.byKey(const Key('achievements-rank-toggle')));
    await t.pumpAndSettle();
    expect(find.text('1　Khánh An'), findsOneWidget);
    expect(find.text('180 XP'), findsOneWidget);
    expect(find.text('2　Ngọc Vy'), findsOneWidget);
    expect(find.text('150 XP'), findsOneWidget);
    expect(find.text('3　Dung · Bạn'), findsOneWidget);
  });

  testWidgets('back and continue learning return to home tab', (t) async {
    await openDemo(t);
    await t.tap(find.byTooltip('Tổ Ong'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 300));
    await t.tap(find.byTooltip('Thêm'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    await t.tap(find.text('Thành tích'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    await t.ensureVisible(find.byKey(const Key('achievements-continue')));
    await t.tap(find.byKey(const Key('achievements-continue')));
    await t.pumpAndSettle();
    expect(find.byType(AchievementsScreen), findsNothing);
    expect(find.text('Chào Dung!'), findsOneWidget);

    await openFromMenu(t);
    await t.tap(find.byTooltip('Quay lại'));
    await t.pumpAndSettle();
    expect(find.byType(AchievementsScreen), findsNothing);
  });

  testWidgets('rapid double tap on continue only pops once and calls once', (
    t,
  ) async {
    var calls = 0;
    await t.pumpWidget(
      MaterialApp(
        theme: FinzDesign.theme(),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () =>
                  openAchievements(context, onContinueLearning: () => calls++),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await t.tap(find.text('Open'));
    await t.pumpAndSettle();
    await t.ensureVisible(find.byKey(const Key('achievements-continue')));
    final button = t.widget<TextButton>(
      find.byKey(const Key('achievements-continue')),
    );
    button.onPressed!();
    button.onPressed!();
    await t.pumpAndSettle();
    expect(calls, 1);
    expect(find.text('Open'), findsOneWidget);
  });

  testWidgets(
    'renders deterministic streak calendar and handles small viewport',
    (t) async {
      t.view.physicalSize = const Size(320, 640);
      t.view.devicePixelRatio = 1;
      t.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);

      await t.pumpWidget(
        MaterialApp(
          theme: FinzDesign.theme(),
          home: AchievementsScreen(now: DateTime(2027, 1, 2)),
        ),
      );
      await t.pumpAndSettle();
      // 2027-01-02 is Saturday (T7); i=0..6 => 29,30,31(✓),1(✓),2(Nay,✓),3,4
      expect(find.text('Nay'), findsOneWidget);
      expect(find.text('✓'), findsNWidgets(3));
      expect(find.text('29'), findsOneWidget);
      expect(find.text('4'), findsOneWidget);

      // Expand all sections and ensure no layout overflow
      await t.tap(find.byKey(const Key('achievements-how-xp')));
      await t.pumpAndSettle();
      await t.ensureVisible(find.byKey(const Key('achievements-badge-1')));
      await t.tap(find.byKey(const Key('achievements-badge-1')));
      await t.pumpAndSettle();
      await t.ensureVisible(find.byKey(const Key('achievements-rank-toggle')));
      await t.tap(find.byKey(const Key('achievements-rank-toggle')));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
    },
  );
}
