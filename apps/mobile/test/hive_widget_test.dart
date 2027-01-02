import 'package:finz_mobile/main.dart';
import 'package:finz_mobile/demo/hive/hive_controller.dart';
import 'package:finz_mobile/demo/hive/hive_game.dart';
import 'package:finz_mobile/shell/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/services.dart';

import 'widget_test.dart' show mockSession;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  Future<void> settle(WidgetTester t) async {
    await t.pump();
    await t.runAsync(() => rootBundle.loadString('assets/game/rooms.json'));
    await t.pumpAndSettle();
  }

  setUp(() => SharedPreferences.setMockInitialValues({}));
  testWidgets('hive lobby locks four nests and starts spending gameplay', (
    t,
  ) async {
    t.platformDispatcher.accessibilityFeaturesTestValue =
        FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    final session = mockSession();
    await t.pumpWidget(FinzApp(session: session, initialRoute: '/demo'));
    await settle(t);
    await t.tap(find.byTooltip('Tổ Ong'));
    await settle(t);
    expect(find.byTooltip('Tiết kiệm · Chưa mở'), findsOneWidget);
    await t.tap(find.byTooltip('Tiết kiệm · Chưa mở'));
    await settle(t);
    expect(find.text('TỔ CHƯA MỞ'), findsOneWidget);
    expect(find.textContaining('Hoàn thành bài'), findsOneWidget);
    await t.tap(find.text('Đóng'));
    await settle(t);
    await t.tap(find.byTooltip('Chi tiêu · Đã mở'));
    await settle(t);
    expect(find.byTooltip('Ví chi dùng'), findsOneWidget);
    expect(find.byTooltip('Khép lại ngày'), findsOneWidget);
    await t.tap(find.byTooltip('Ví chi dùng'));
    await settle(t);
    expect(find.text('Chia tiền cho 7 ngày'), findsOneWidget);
    await t.tap(find.text('Xác nhận kế hoạch'));
    await settle(t);
    await t.tap(find.byTooltip('Khép lại ngày'));
    await settle(t);
    await t.tap(find.text('Ngủ đến ngày 2'));
    await settle(t);
    expect(find.textContaining('2/7'), findsWidgets);
    await t.binding.handlePopRoute();
    await settle(t);
    expect(find.byTooltip('Chi tiêu · Đã mở'), findsOneWidget);
    await t.tap(find.byTooltip('Chi tiêu · Đã mở'));
    await settle(t);
    expect(find.textContaining('2/7'), findsWidgets);
    await t.pumpWidget(const SizedBox.shrink());
    session.dispose();
  });
  testWidgets('Android Back cannot abandon an active coffee shift', (t) async {
    final c = HiveController();
    c.split(300, 150);
    for (var i = 0; i < 4; i++) {
      c.nextDay();
    }
    await t.pumpWidget(
      MaterialApp(
        theme: FinzDesign.theme(),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => HiveGame(controller: c),
                ),
              ),
              child: const Text('start'),
            ),
          ),
        ),
      ),
    );
    await t.tap(find.text('start'));
    await settle(t);
    c.startShift();
    await settle(t);
    await t.binding.handlePopRoute();
    await settle(t);
    expect(find.byTooltip('Khép lại ngày'), findsOneWidget);
    expect(find.text('Giao ly cho An trước khi về nhé.'), findsOneWidget);
    await t.pumpWidget(const SizedBox.shrink());
    c.dispose();
  });
  testWidgets('walking pauses while editing a HUD wallet dialog', (t) async {
    final c = HiveController();
    await t.pumpWidget(
      MaterialApp(
        theme: FinzDesign.theme(),
        home: HiveGame(controller: c),
      ),
    );
    await settle(t);
    await t.tap(find.byTooltip('Lịch'));
    await t.pump(const Duration(milliseconds: 20));
    await t.tap(find.byTooltip('Ví chi dùng'));
    await t.pump(const Duration(milliseconds: 300));
    await t.drag(find.byType(Slider).first, const Offset(70, 0));
    await t.pump();
    final draft = t.widget<Slider>(find.byType(Slider).first).value;
    expect(draft, isNot(300));
    await t.pump(const Duration(seconds: 3));
    expect(t.widget<Slider>(find.byType(Slider).first).value, draft);
    await t.pumpWidget(const SizedBox.shrink());
    c.dispose();
  });
  testWidgets(
    'Home game card starts spending directly and Back returns to lobby',
    (t) async {
      t.platformDispatcher.accessibilityFeaturesTestValue =
          FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
      final session = mockSession();
      await t.pumpWidget(FinzApp(session: session, initialRoute: '/demo'));
      await settle(t);
      await t.ensureVisible(find.text('Vào Tổ Ong →'));
      await settle(t);
      await t.tap(find.text('Vào Tổ Ong →'));
      await settle(t);
      expect(find.byTooltip('Ví chi dùng'), findsOneWidget);
      await t.binding.handlePopRoute();
      await settle(t);
      expect(find.byTooltip('Chi tiêu · Đã mở'), findsOneWidget);
      await t.pumpWidget(const SizedBox.shrink());
      session.dispose();
    },
  );
}
