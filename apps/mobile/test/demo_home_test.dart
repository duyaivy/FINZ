import 'package:finz_mobile/main.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/services.dart';

import 'widget_test.dart' show mockSession;

void main() {
  Future<void> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final session = mockSession();
    addTearDown(session.dispose);
    await tester.pumpWidget(FinzApp(session: session, initialRoute: '/demo'));
    await tester.pumpAndSettle();
  }

  testWidgets('demo opens native learning home with original fixture', (
    t,
  ) async {
    await open(t);
    expect(find.text('Chào Dung!'), findsOneWidget);
    expect(find.text('Lập kế hoạch tài chính cá nhân'), findsOneWidget);
    expect(find.byTooltip('Học tiếp bài 1'), findsOneWidget);
    expect(find.byTooltip('Bài 2'), findsOneWidget);
    expect(find.byTooltip('Trang chủ'), findsOneWidget);
    expect(find.text('120 XP'), findsOneWidget);
    expect(find.byKey(const Key('login')), findsNothing);
  });

  testWidgets('lesson popover previews and returns without changing XP', (
    t,
  ) async {
    await open(t);
    await t.tap(find.byTooltip('Học tiếp bài 1'));
    await t.pumpAndSettle();
    expect(find.text('Bài 01 · Đang học'), findsOneWidget);
    expect(find.text('50% · Còn 3 phút'), findsOneWidget);
    await t.tap(find.text('Tiếp tục học →'));
    await t.pumpAndSettle();
    expect(
      find.text('Bạn đang kiểm soát tiền hay bị tiền kiểm soát?'),
      findsOneWidget,
    );
    await t.tap(find.text('Đóng'));
    await t.pumpAndSettle();
    expect(find.text('120 XP'), findsOneWidget);
    await t.tap(find.byTooltip('Bài 2'));
    await t.pumpAndSettle();
    expect(find.text('0% · Chưa bắt đầu'), findsOneWidget);
    await t.tap(find.text('Bắt đầu học →'));
    await t.pumpAndSettle();
    expect(
      find.text('Những yếu tố bên ngoài đang ảnh hưởng cách bạn tiêu tiền'),
      findsOneWidget,
    );
  });

  testWidgets('scroll dismisses lesson and score opens explanation', (t) async {
    await open(t);
    await t.tap(find.byTooltip('Học tiếp bài 1'));
    await t.pumpAndSettle();
    await t.drag(
      find.byKey(const Key('learning-scroll')),
      const Offset(0, -180),
    );
    await t.pumpAndSettle();
    expect(find.text('50% · Còn 3 phút'), findsNothing);
    await t.drag(
      find.byKey(const Key('learning-scroll')),
      const Offset(0, 600),
    );
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('120 điểm kinh nghiệm'));
    await t.pumpAndSettle();
    expect(find.textContaining('Tối đa 15 XP mỗi bài.'), findsOneWidget);
  });

  testWidgets('small viewport and large text keep controls reachable', (
    t,
  ) async {
    await open(t);
    t.view.physicalSize = const Size(320, 640);
    t.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    await t.pumpAndSettle();
    await t.ensureVisible(find.byTooltip('Bài 3'));
    await t.tap(find.byTooltip('Bài 3'));
    await t.pumpAndSettle();
    expect(find.text('Bài 03 · Chưa học'), findsOneWidget);
  });
  testWidgets(
    'same lesson toggles closed and another lesson switches preview',
    (t) async {
      await open(t);
      await t.tap(find.byTooltip('Học tiếp bài 1'));
      await t.pumpAndSettle();
      await t.tap(find.byTooltip('Học tiếp bài 1'));
      await t.pumpAndSettle();
      expect(find.text('50% · Còn 3 phút'), findsNothing);
      await t.tap(find.byTooltip('Học tiếp bài 1'));
      await t.pumpAndSettle();
      await t.tap(find.byTooltip('Bài 2'));
      await t.pumpAndSettle();
      expect(find.text('Bài 02 · Chưa học'), findsOneWidget);
    },
  );

  testWidgets('Home returns to the top and Escape restores node focus', (
    t,
  ) async {
    await open(t);
    await t.drag(
      find.byKey(const Key('learning-scroll')),
      const Offset(0, -300),
    );
    await t.pumpAndSettle();
    expect(t.getTopLeft(find.text('Chào Dung!')).dy, lessThan(0));
    await t.tap(find.byTooltip('Trang chủ'));
    await t.pumpAndSettle();
    expect(t.getTopLeft(find.text('Chào Dung!')).dy, greaterThan(0));
    await t.tap(find.byTooltip('Học tiếp bài 1'));
    await t.pumpAndSettle();
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await t.pumpAndSettle();
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.pumpAndSettle();
    expect(find.text('50% · Còn 3 phút'), findsOneWidget);
  });
}
