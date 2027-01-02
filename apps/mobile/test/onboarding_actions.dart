import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> tapOnboarding(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      finder,
      200,
      scrollable: find.byType(Scrollable).first,
    );
  }
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> completeOnboarding(WidgetTester tester) async {
  for (final key in ['Q01-F', 'Q02-B', 'Q03-F', 'Q04-B', 'Q05-D', 'Q06-A']) {
    await tapOnboarding(tester, find.byKey(ValueKey(key)));
    await tapOnboarding(
      tester,
      find.text(key.startsWith('Q06') ? 'Hoàn tất' : 'Tiếp tục'),
    );
    // Real HTTP can outlive pumpAndSettle when no animation is scheduled.
    for (var attempt = 0; attempt < 150; attempt++) {
      await tester.pump(const Duration(milliseconds: 100));
      final save = find.widgetWithText(OutlinedButton, 'Lưu nháp');
      if (save.evaluate().isNotEmpty &&
          tester.widget<OutlinedButton>(save).onPressed != null) {
        break;
      }
      if (find.text('Khung ứng dụng người học').evaluate().isNotEmpty) break;
    }
  }
}
