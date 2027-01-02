import 'dart:convert';

import 'package:finz_mobile/demo/demo_shell.dart';
import 'package:finz_mobile/demo/hive/hive_controller.dart';
import 'package:finz_mobile/demo/hive/hive_store.dart';
import 'package:finz_mobile/shell/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('native hive lobby, wallet, map, next day and disk resume', (
    t,
  ) async {
    t.platformDispatcher.accessibilityFeaturesTestValue =
        FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final store = PreferencesHiveStore();
    await store.write(jsonEncode(HiveController().toJson()));
    final controller = HiveController(store: store);
    await controller.restore();
    await t.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: FinzDesign.theme(),
        home: DemoShell(hiveController: controller),
      ),
    );
    await t.pumpAndSettle();
    await binding.convertFlutterSurfaceToImage();
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Tổ Ong'));
    await t.pumpAndSettle();
    await binding.takeScreenshot('issue-92-android-lobby');
    await t.tap(find.byTooltip('Chi tiêu · Đã mở'));
    await t.pumpAndSettle();
    await binding.takeScreenshot('issue-92-android-game');
    await t.tap(find.byTooltip('Ví chi dùng'));
    await t.pumpAndSettle();
    await binding.takeScreenshot('issue-92-android-wallet');
    await t.tap(find.text('Xác nhận kế hoạch'));
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Khép lại ngày'));
    await t.pumpAndSettle();
    await t.tap(find.text('Ngủ đến ngày 2'));
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Cửa hàng'));
    await t.pumpAndSettle();
    await binding.takeScreenshot('issue-92-android-shop');
    expect(controller.room, 1);
    expect(controller.day, 2);
    await t.tap(find.byTooltip('Thực phẩm'));
    await t.pumpAndSettle();
    expect(find.text('Giỏ thực phẩm'), findsOneWidget);
    await t.tap(find.text('Mang giỏ ra quầy'));
    await t.pumpAndSettle();
    await t.tap(find.text('Thanh toán 200.000 ₫'));
    await t.pumpAndSettle();
    expect(controller.food, true);
    expect(controller.money, [350, 300, 150]);
    await binding.takeScreenshot('issue-92-android-purchase');
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    await controller.flush();
    await t.pumpWidget(const SizedBox.shrink());
    controller.dispose();
    final resumed = HiveController(store: PreferencesHiveStore());
    await resumed.restore();
    expect(resumed.day, 2);
    expect(resumed.food, true);
    expect(resumed.money, [350, 300, 150]);
    await t.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: FinzDesign.theme(),
        home: DemoShell(hiveController: resumed),
      ),
    );
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Tổ Ong'));
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Chi tiêu · Đã mở'));
    await t.pumpAndSettle();
    expect(find.textContaining('2/7'), findsWidgets);
    await binding.takeScreenshot('issue-92-android-resume');
    await t.pumpWidget(const SizedBox.shrink());
    resumed.dispose();
  });
}
