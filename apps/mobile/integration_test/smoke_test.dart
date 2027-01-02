import 'package:finz_mobile/core/api_client.dart';
import 'package:finz_mobile/core/config.dart';
import 'package:finz_mobile/core/token_store.dart';
import 'package:finz_mobile/core/session.dart';
import 'package:finz_mobile/main.dart';

import '../test/onboarding_actions.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('native secure storage roundtrip', (tester) async {
    final store = SecureTokenStore(namespace: 'integration-smoke');
    try {
      await store.clear();
      await store.write(
        const TokenPair('synthetic-access', 'synthetic-refresh', 600),
      );
      expect((await store.read())!.refreshToken, 'synthetic-refresh');
      await store.clear();
      expect(await store.read(), isNull);
    } finally {
      await store.clear();
    }
  });

  testWidgets('real dev HTTP health from Android emulator', (tester) async {
    final api = ApiClient(
      config: ApiConfig(
        baseUrl: const String.fromEnvironment(
          'SMOKE_API_BASE_URL',
          defaultValue: 'http://10.0.2.2:18027',
        ),
      ),
      httpClient: http.Client(),
    );
    try {
      final health = await api.request('GET', '/api/health');
      expect(health['status'], 'UP');
      expect(health['service'], 'finz-api');
    } finally {
      api.close();
    }
  });

  testWidgets('mock auth, home, API check, navigation and logout on Android', (
    tester,
  ) async {
    final session = createSession(
      ApiConfig(baseUrl: 'http://10.0.2.2:8080', mock: true),
    );
    await tester.pumpWidget(FinzApp(session: session));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('email')), 'demo@example.test');
    await tester.enterText(
      find.byKey(const Key('password')),
      'synthetic-input',
    );
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.ensureVisible(find.byKey(const Key('login')));
    await tester.tap(find.byKey(const Key('login')));
    await tester.pumpAndSettle();
    await completeOnboarding(tester);
    expect(find.text('Khung ứng dụng người học'), findsOneWidget);
    await tester.tap(find.byKey(const Key('health')));
    await tester.pumpAndSettle();
    expect(find.text('API sẵn sàng.'), findsOneWidget);
    expect(find.text('Ôn tập'), findsNothing);
    expect(find.text('Tổ Ong'), findsNothing);
    await tester.tap(find.byTooltip('Hồ sơ'));
    await tester.pumpAndSettle();
    expect(find.text('XP: 0'), findsOneWidget);
    await tester.tap(find.byTooltip('Đăng xuất'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('login')), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    session.dispose();
  });
  testWidgets('real dev login, onboarding, refresh, restore and logout', (
    tester,
  ) async {
    final auth = SessionController(
      api: ApiClient(
        config: ApiConfig(
          baseUrl: const String.fromEnvironment(
            'SMOKE_API_BASE_URL',
            defaultValue: 'http://10.0.2.2:18027',
          ),
        ),
        httpClient: http.Client(),
      ),
      store: MemoryTokenStore(),
    );
    await tester.pumpWidget(FinzApp(session: auth));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('email')),
      const String.fromEnvironment('SMOKE_EMAIL'),
    );
    await tester.enterText(
      find.byKey(const Key('password')),
      const String.fromEnvironment('SMOKE_PASSWORD'),
    );
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.ensureVisible(find.byKey(const Key('login')));
    await tester.tap(find.byKey(const Key('login')));
    await tester.pumpAndSettle();
    for (var attempt = 0; attempt < 150 && auth.busy; attempt++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(auth.isAuthenticated, true, reason: auth.error);
    await tester.pumpAndSettle();
    expect(find.text('Độ tuổi của bạn là?'), findsOneWidget);
    await completeOnboarding(tester);
    expect(find.text('Khung ứng dụng người học'), findsOneWidget);
    expect(
      (await auth.request('GET', '/api/v1/me/learning'))['onboardingStatus'],
      'completed',
    );
    await auth.refresh();
    await tester.tap(find.byTooltip('Đăng xuất'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('login')), findsOneWidget);
    await auth.login(
      const String.fromEnvironment('SMOKE_EMAIL'),
      const String.fromEnvironment('SMOKE_PASSWORD'),
    );
    await tester.pumpAndSettle();
    for (
      var attempt = 0;
      attempt < 150 && find.text('Khung ứng dụng người học').evaluate().isEmpty;
      attempt++
    ) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Khung ứng dụng người học'), findsOneWidget);
    expect(find.text('Độ tuổi của bạn là?'), findsNothing);
    await auth.logout();
    await tester.pumpWidget(const SizedBox.shrink());
    auth.dispose();
  }, skip: !const bool.fromEnvironment('SMOKE_LIVE_AUTH'));
}
