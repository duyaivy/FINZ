import 'package:finz_mobile/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'widget_test.dart' show mockSession;

import 'package:finz_mobile/demo/spending/spending_sheet.dart';
import 'package:finz_mobile/demo/spending/receipt_picker.dart';
import 'package:finz_mobile/shell/design_system.dart';

import 'dart:async';

class WidgetReceiptPicker implements ReceiptPicker {
  int calls = 0;
  final next = Completer<ReceiptImage?>();
  @override
  Future<ReceiptImage?> pick() {
    calls++;
    return next.future;
  }
}

void main() {
  Future<void> openSheet(
    WidgetTester t,
    WidgetReceiptPicker picker, {
    bool allowed = true,
  }) async {
    await t.pumpWidget(
      MaterialApp(
        theme: FinzDesign.theme(),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showSpendingCheck(
                context,
                imageAllowed: allowed,
                picker: picker,
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await t.tap(find.text('open'));
    await t.pumpAndSettle();
  }

  testWidgets('spending sample, manual price, reset and reopen', (t) async {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    final session = mockSession();
    await t.pumpWidget(FinzApp(session: session, initialRoute: '/demo'));
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Kiểm tra chi tiêu'));
    await t.pumpAndSettle();
    expect(find.text('Link sản phẩm'), findsOneWidget);
    await t.tap(find.text('Thử dữ liệu mẫu'));
    await t.pumpAndSettle();
    expect(
      find.text(
        'Mua món này sẽ vượt 150.000đ so với ngân sách. Bạn có thể lưu lại và cân nhắc sau.',
      ),
      findsOneWidget,
    );
    await t.enterText(find.byKey(const Key('spending-price')), '450.000');
    await t.pumpAndSettle();
    expect(find.textContaining('Mua món này sẽ vượt'), findsNothing);
    await t.ensureVisible(find.text('Kiểm tra ngân sách'));
    await t.tap(find.text('Kiểm tra ngân sách'));
    await t.pumpAndSettle();
    expect(find.text('Nếu mua, bạn còn 50.000đ.'), findsOneWidget);
    await t.ensureVisible(find.text('Xóa dữ liệu'));
    await t.tap(find.text('Xóa dữ liệu'));
    await t.pumpAndSettle();
    expect(
      t
          .widget<TextField>(find.byKey(const Key('spending-price')))
          .controller!
          .text,
      isEmpty,
    );
    await t.tap(find.byTooltip('Đóng'));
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
    await t.pumpWidget(const SizedBox.shrink());
    session.dispose();
  });
  testWidgets(
    'after mode requires consent and local image, then clears on mode switch',
    (t) async {
      final picker = WidgetReceiptPicker();
      await openSheet(t, picker);
      await t.tap(find.text('SAU KHI CHI'));
      await t.pumpAndSettle();
      expect(
        t
            .widget<OutlinedButton>(find.byKey(const Key('spending-pick')))
            .onPressed,
        isNull,
      );
      expect(picker.calls, 0);
      await t.tap(find.byKey(const Key('spending-consent')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('spending-pick')));
      await t.pumpAndSettle();
      expect(picker.calls, 1);
      picker.next.complete(
        const ReceiptImage(
          name: 'receipt-local.png',
          path: '/local/receipt.png',
        ),
      );
      await t.pumpAndSettle();
      expect(find.text('receipt-local.png'), findsOneWidget);
      await t.enterText(find.byKey(const Key('spending-budget')), '500.000');
      await t.enterText(find.byKey(const Key('spending-price')), '650.000');
      await t.ensureVisible(find.text('Kiểm tra ngân sách'));
      await t.tap(find.text('Kiểm tra ngân sách'));
      await t.pumpAndSettle();
      expect(
        find.text(
          'Đã vượt 150.000đ so với ngân sách. Hãy rà lại các khoản chưa cần chi.',
        ),
        findsOneWidget,
      );
      await t.ensureVisible(find.text('TRƯỚC KHI MUA'));
      await t.tap(find.text('TRƯỚC KHI MUA'));
      await t.pumpAndSettle();
      expect(find.text('receipt-local.png'), findsNothing);
      expect(
        t
            .widget<TextField>(find.byKey(const Key('spending-budget')))
            .controller!
            .text,
        isEmpty,
      );
    },
  );
  testWidgets('minor cannot switch to image mode and existing inputs remain', (
    t,
  ) async {
    final picker = WidgetReceiptPicker();
    await openSheet(t, picker, allowed: false);
    await t.enterText(find.byKey(const Key('spending-budget')), '123.000');
    await t.ensureVisible(find.text('SAU KHI CHI'));
    await t.tap(find.text('SAU KHI CHI'));
    await t.pumpAndSettle();
    expect(
      find.text('Tính năng ảnh giao dịch dành cho người từ 18 tuổi.'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('spending-consent')), findsNothing);
    expect(picker.calls, 0);
    expect(
      t
          .widget<TextField>(find.byKey(const Key('spending-budget')))
          .controller!
          .text,
      '123.000',
    );
  });
  testWidgets(
    'small screen with keyboard and large text scrolls and Back dismisses',
    (t) async {
      t.view.physicalSize = const Size(320, 640);
      t.view.devicePixelRatio = 1;
      t.view.viewInsets = const FakeViewPadding(bottom: 240);
      t.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      addTearDown(t.view.resetViewInsets);
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      await openSheet(t, WidgetReceiptPicker());
      await t.ensureVisible(find.text('Thử dữ liệu mẫu'));
      await t.tap(find.text('Thử dữ liệu mẫu'));
      await t.pumpAndSettle();
      expect(find.textContaining('Mua món này sẽ vượt'), findsOneWidget);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(find.text('Link sản phẩm'), findsNothing);
    },
  );
  testWidgets('consent checkbox announces its purpose to a screen reader', (
    t,
  ) async {
    final semantics = t.ensureSemantics();

    await openSheet(t, WidgetReceiptPicker());
    await t.tap(find.text('SAU KHI CHI'));
    await t.pumpAndSettle();
    expect(
      t.getSemantics(find.byKey(const Key('spending-consent'))).label,
      'Tôi từ 18 tuổi và đồng ý dùng ảnh đã chọn.',
    );
    semantics.dispose();
  });
}
