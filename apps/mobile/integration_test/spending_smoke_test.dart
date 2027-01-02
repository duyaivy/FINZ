import 'dart:convert';

import 'package:finz_mobile/core/config.dart';
import 'package:finz_mobile/main.dart';
import 'package:finz_mobile/demo/hive/hive_controller.dart';
import 'package:finz_mobile/demo/hive/hive_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets(
    'native spending sample, reset, consent, real local picker and after result',
    (t) async {
      t.platformDispatcher.accessibilityFeaturesTestValue =
          FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
      await PreferencesHiveStore().write(jsonEncode(HiveController().toJson()));
      final session = createSession(
        ApiConfig(baseUrl: 'http://10.0.2.2:8080', mock: true),
      );
      await t.pumpWidget(FinzApp(session: session, initialRoute: '/demo'));
      await t.pumpAndSettle();
      await binding.convertFlutterSurfaceToImage();
      await t.pumpAndSettle();
      await t.tap(find.byTooltip('Tổ Ong'));
      await t.pumpAndSettle();
      await t.tap(find.byTooltip('Kiểm tra chi tiêu'));
      await t.pumpAndSettle();
      await binding.takeScreenshot('issue-93-android-before');
      await t.tap(find.text('Thử dữ liệu mẫu'));
      await t.pumpAndSettle();
      expect(
        find.text(
          'Mua món này sẽ vượt 150.000đ so với ngân sách. Bạn có thể lưu lại và cân nhắc sau.',
        ),
        findsOneWidget,
      );
      await binding.takeScreenshot('issue-93-android-result');
      await t.ensureVisible(find.text('Xóa dữ liệu'));
      await t.tap(find.text('Xóa dữ liệu'));
      await t.pumpAndSettle();
      expect(
        t
            .widget<TextField>(find.byKey(const Key('spending-budget')))
            .controller!
            .text,
        isEmpty,
      );
      await t.ensureVisible(find.text('SAU KHI CHI'));
      await t.tap(find.text('SAU KHI CHI'));
      await t.pumpAndSettle();
      expect(
        t
            .widget<OutlinedButton>(find.byKey(const Key('spending-pick')))
            .onPressed,
        isNull,
      );
      await t.tap(find.byKey(const Key('spending-consent')));
      await t.pumpAndSettle();
      await binding.takeScreenshot('issue-93-android-consent');
      debugPrint('FINZ_NATIVE_PICKER_WAIT');
      await t.tap(find.byKey(const Key('spending-pick')));
      for (
        var i = 0;
        i < 600 && find.text('Chưa chọn ảnh').evaluate().isNotEmpty;
        i++
      ) {
        await t.pump(const Duration(milliseconds: 100));
      }
      await t.pumpAndSettle();
      expect(
        find.text('Chưa chọn ảnh'),
        findsNothing,
        reason: 'Select seeded local image in Android Photo Picker',
      );
      await binding.takeScreenshot('issue-93-android-local-image');
      await t.enterText(find.byKey(const Key('spending-budget')), '500.000');
      await t.enterText(find.byKey(const Key('spending-price')), '650.000');
      await t.testTextInput.receiveAction(TextInputAction.done);
      await t.pumpAndSettle();
      await t.ensureVisible(find.text('Kiểm tra ngân sách'));
      await t.tap(find.text('Kiểm tra ngân sách'));
      await t.pumpAndSettle();
      expect(
        find.text(
          'Đã vượt 150.000đ so với ngân sách. Hãy rà lại các khoản chưa cần chi.',
        ),
        findsOneWidget,
      );
      await binding.takeScreenshot('issue-93-android-after-result');
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      await t.tap(find.byTooltip('Kiểm tra chi tiêu'));
      await t.pumpAndSettle();
      expect(
        t
            .widget<TextField>(find.byKey(const Key('spending-link')))
            .controller!
            .text,
        isEmpty,
      );
      expect(find.byKey(const Key('spending-consent')), findsNothing);
      await t.pumpWidget(const SizedBox.shrink());
      session.dispose();
    },
  );
}
