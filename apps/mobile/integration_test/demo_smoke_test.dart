import 'package:finz_mobile/core/config.dart';
import 'package:finz_mobile/main.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('native demo home, popover, preview and back', (tester) async {
    final session = createSession(
      ApiConfig(baseUrl: 'http://10.0.2.2:8080', mock: true),
    );
    await tester.pumpWidget(FinzApp(session: session, initialRoute: '/demo'));
    await tester.pumpAndSettle();
    await binding.convertFlutterSurfaceToImage();
    await tester.pumpAndSettle();
    expect(find.text('Chào Dung!'), findsOneWidget);
    await binding.takeScreenshot('issue-91-android-home');
    await tester.tap(find.byTooltip('Học tiếp bài 1'));
    await tester.pumpAndSettle();
    expect(find.text('50% · Còn 3 phút'), findsOneWidget);
    await binding.takeScreenshot('issue-91-android-lesson');
    await tester.tap(find.text('Tiếp tục học →'));
    await tester.pumpAndSettle();
    expect(
      find.text('Bạn đang kiểm soát tiền hay bị tiền kiểm soát?'),
      findsOneWidget,
    );
    await binding.takeScreenshot('issue-91-android-preview');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Chào Dung!'), findsOneWidget);
    await tester.drag(
      find.byKey(const Key('learning-scroll')),
      const Offset(0, -400),
    );
    await tester.pumpAndSettle();
    expect(find.text('Vào Tổ Ong →'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpWidget(const SizedBox.shrink());
    session.dispose();
  });
}
