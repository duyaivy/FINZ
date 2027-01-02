import 'package:finz_mobile/core/api_client.dart';
import 'package:finz_mobile/core/config.dart';
import 'package:finz_mobile/core/mock_api.dart';
import 'package:finz_mobile/core/session.dart';
import 'package:finz_mobile/core/token_store.dart';
import 'package:finz_mobile/main.dart';

import 'onboarding_actions.dart';

import 'package:finz_mobile/shell/home_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

SessionController mockSession() => SessionController(
  api: ApiClient(
    config: ApiConfig(baseUrl: 'http://10.0.2.2:8080', mock: true),
    httpClient: MockApiClient(),
  ),
  store: MemoryTokenStore(),
);

void main() {
  testWidgets('auth gate, mock login, shell navigation and logout', (
    tester,
  ) async {
    final session = mockSession();
    await tester.pumpWidget(FinzApp(session: session));
    await tester.pumpAndSettle();
    expect(find.text('Đăng nhập'), findsWidgets);
    expect(find.text('Môi trường mock'), findsOneWidget);
    expect(find.text('Khung ứng dụng người học'), findsNothing);
    await tester.enterText(
      find.byKey(const Key('email')),
      'learner@example.test',
    );
    await tester.enterText(find.byKey(const Key('password')), 'typed-by-user');
    await tester.tap(find.byKey(const Key('login')));
    await tester.pumpAndSettle();
    await completeOnboarding(tester);
    expect(find.text('Khung ứng dụng người học'), findsOneWidget);
    expect(find.text('Ôn tập'), findsNothing);
    expect(find.text('Tổ Ong'), findsNothing);
    await tester.tap(find.byTooltip('Hồ sơ'));
    await tester.pumpAndSettle();
    expect(find.text('XP: 0'), findsOneWidget);
    await tester.tap(find.byTooltip('Đăng xuất'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('login')), findsOneWidget);
    expect(session.isAuthenticated, isFalse);
  });

  testWidgets(
    'shell navigation retains enabled review and simulation sections',
    (tester) async {
      final session = mockSession();
      await session.login('learner@example.test', 'synthetic');
      await tester.pumpWidget(
        MaterialApp(
          home: HomePage(
            session: session,
            featureFlags: const {
              'learningEnabled': true,
              'reviewEnabled': true,
              'simulationEnabled': true,
            },
          ),
        ),
      );
      await tester.tap(find.text('Ôn tập').last);
      await tester.pumpAndSettle();
      expect(find.text('Thẻ ôn theo nhịp học'), findsOneWidget);
      await tester.tap(find.text('Tổ Ong').last);
      await tester.pumpAndSettle();
      expect(find.text('Tình huống mô phỏng'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      session.dispose();
    },
  );

  testWidgets('deep link home cannot bypass auth', (tester) async {
    final session = mockSession();
    await tester.pumpWidget(FinzApp(session: session, initialRoute: '/home'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('login')), findsOneWidget);
    expect(find.text('Khung ứng dụng người học'), findsNothing);
  });

  testWidgets('network login failure gives safe error and re-enables submit', (
    tester,
  ) async {
    final session = SessionController(
      api: ApiClient(
        config: ApiConfig(baseUrl: 'http://10.0.2.2:8080'),
        httpClient: MockClient(
          (r) async => throw http.ClientException('sensitive diagnostic'),
        ),
      ),
      store: MemoryTokenStore(),
    );
    await tester.pumpWidget(FinzApp(session: session));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('email')),
      'learner@example.test',
    );
    await tester.enterText(find.byKey(const Key('password')), 'typed-by-user');
    await tester.tap(find.byKey(const Key('login')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Không thể kết nối'), findsOneWidget);
    expect(find.textContaining('sensitive'), findsNothing);
    expect(
      tester.widget<FilledButton>(find.byKey(const Key('login'))).onPressed,
      isNotNull,
    );
  });

  testWidgets('form validates before making login request', (tester) async {
    var calls = 0;
    final session = SessionController(
      api: ApiClient(
        config: ApiConfig(baseUrl: 'http://10.0.2.2:8080'),
        httpClient: MockClient((r) async {
          calls++;
          return http.Response('{}', 400);
        }),
      ),
      store: MemoryTokenStore(),
    );
    await tester.pumpWidget(FinzApp(session: session));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('login')));
    await tester.pumpAndSettle();
    expect(find.text('Nhập email hợp lệ.'), findsOneWidget);
    expect(calls, 0);
  });
}
