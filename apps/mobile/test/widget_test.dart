import 'package:flutter_test/flutter_test.dart';

import 'package:finz_mobile/main.dart';

void main() {
  testWidgets('Home page shows FinZ learner shell', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const FinzApp());

    expect(find.text('FinZ'), findsWidgets);
    expect(find.text('Khung ứng dụng người học'), findsOneWidget);
    expect(find.text('Tổ Ong'), findsOneWidget);
  });
}
