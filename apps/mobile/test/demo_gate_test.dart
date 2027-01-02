import 'package:finz_mobile/core/api_client.dart';
import 'package:finz_mobile/core/config.dart';
import 'package:finz_mobile/core/session.dart';
import 'package:finz_mobile/core/token_store.dart';
import 'package:finz_mobile/main.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

import 'widget_test.dart' show mockSession;

void main() {
  testWidgets('live config cannot enter demo or call backend through demo', (
    t,
  ) async {
    var requests = 0;
    final session = SessionController(
      api: ApiClient(
        config: ApiConfig(baseUrl: 'https://example.test'),
        httpClient: MockClient((r) async {
          requests++;
          throw StateError('Unexpected network request');
        }),
      ),
      store: MemoryTokenStore(),
    );
    await t.pumpWidget(FinzApp(session: session, initialRoute: '/demo'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('login')), findsOneWidget);
    expect(find.text('Chào Dung!'), findsNothing);
    expect(requests, 0);
    await t.pumpWidget(const SizedBox.shrink());
    session.dispose();
  });
  testWidgets('back and Escape dismiss popover without leaving home', (
    t,
  ) async {
    final session = mockSession();
    await t.pumpWidget(FinzApp(session: session, initialRoute: '/demo'));
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Học tiếp bài 1'));
    await t.pumpAndSettle();
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await t.pumpAndSettle();
    expect(find.text('50% · Còn 3 phút'), findsNothing);
    await t.tap(find.byTooltip('Học tiếp bài 1'));
    await t.pumpAndSettle();
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(find.text('Chào Dung!'), findsOneWidget);
    expect(find.text('50% · Còn 3 phút'), findsNothing);
    await t.pumpWidget(const SizedBox.shrink());
    session.dispose();
  });
}
