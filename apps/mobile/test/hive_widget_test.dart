import 'dart:async';
import 'dart:convert';

import 'package:finz_mobile/demo/demo_shell.dart';
import 'package:finz_mobile/demo/hive/hive_store.dart';
import 'package:finz_mobile/main.dart';
import 'package:finz_mobile/demo/hive/hive_controller.dart';
import 'package:finz_mobile/demo/hive/hive_game.dart';
import 'package:finz_mobile/shell/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/services.dart';

import 'widget_test.dart' show mockSession;

class _PendingReadStore implements HiveStore {
  _PendingReadStore(this.readCompleter);
  final Completer<String?> readCompleter;
  int writes = 0;

  @override
  Future<String?> read() => readCompleter.future;

  @override
  Future<void> write(String json) async {
    writes++;
  }
}

class _FlakyHiveStore implements HiveStore {
  String? value;
  bool failWrites = true;

  @override
  Future<String?> read() async => value;

  @override
  Future<void> write(String json) async {
    if (failWrites) throw StateError('disk write failed');
    value = json;
  }
}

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
  testWidgets(
    'Home card waits for pending restore before entering or mutating gameplay',
    (t) async {
      t.platformDispatcher.accessibilityFeaturesTestValue =
          FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
      final saved = HiveController();
      saved.split(300, 150);
      saved.nextDay();
      saved.pay(HiveExpense.food);
      final snapshot = jsonEncode(saved.toJson());
      saved.dispose();

      final completer = Completer<String?>();
      final store = _PendingReadStore(completer);
      final controller = HiveController(store: store);

      await t.pumpWidget(
        MaterialApp(
          theme: FinzDesign.theme(),
          home: DemoShell(hiveController: controller),
        ),
      );
      await t.pump();
      await t.ensureVisible(find.text('Vào Tổ Ong →'));
      await t.tap(find.text('Vào Tổ Ong →'));
      await t.pump();

      expect(find.byTooltip('Ví chi dùng'), findsNothing);
      expect(find.byTooltip('Chi tiêu · Đã mở'), findsOneWidget);
      expect(find.text('Đang tải tiến độ đã lưu...'), findsOneWidget);
      await t.tap(find.byTooltip('Chi tiêu · Đã mở'));
      await t.pump();
      expect(find.byTooltip('Ví chi dùng'), findsNothing);
      expect(controller.day, 1);
      expect(controller.planned, false);
      expect(store.writes, 0);

      completer.complete(snapshot);
      await settle(t);
      expect(find.text('Đang tải tiến độ đã lưu...'), findsNothing);

      await t.tap(find.byTooltip('Chi tiêu · Đã mở'));
      await settle(t);
      expect(find.textContaining('2/7'), findsWidgets);
      expect(controller.day, 2);
      expect(controller.food, true);
      expect(controller.money, [350, 300, 150]);
      expect(store.writes, 0);

      await t.pumpWidget(const SizedBox.shrink());
      controller.dispose();
    },
  );
  testWidgets(
    'HiveGame shows save failure warning and retries without losing progress',
    (t) async {
      final store = _FlakyHiveStore();
      final controller = HiveController(store: store);
      await controller.restore();

      await t.pumpWidget(
        MaterialApp(
          theme: FinzDesign.theme(),
          home: HiveGame(controller: controller),
        ),
      );
      await settle(t);
      await t.tap(find.byTooltip('Ví chi dùng'));
      await settle(t);
      await t.tap(find.text('Xác nhận kế hoạch'));
      await settle(t);

      expect(controller.planned, true);
      expect(controller.saveFailed, true);
      expect(
        find.text(
          'Chưa lưu được tiến độ trên thiết bị. Giữ ứng dụng mở để thử lại.',
        ),
        findsOneWidget,
      );
      expect(find.text('Thử lại'), findsOneWidget);
      expect(store.value, isNull);

      store.failWrites = false;
      await t.tap(find.text('Thử lại'));
      await settle(t);

      expect(controller.saveFailed, false);
      expect(find.text('Thử lại'), findsNothing);
      expect(
        (jsonDecode(store.value!) as Map<String, dynamic>)['planned'],
        true,
      );

      await t.pumpWidget(const SizedBox.shrink());
      controller.dispose();
    },
  );
}
