import 'package:finz_mobile/core/api_client.dart';
import 'package:finz_mobile/core/config.dart';
import 'package:finz_mobile/core/token_store.dart';
import 'package:finz_mobile/main.dart';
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
    expect(find.text('Khung ứng dụng người học'), findsOneWidget);
    await tester.tap(find.byKey(const Key('health')));
    await tester.pumpAndSettle();
    expect(find.text('API sẵn sàng.'), findsOneWidget);
    await tester.tap(find.text('Ôn tập').last);
    await tester.pumpAndSettle();
    expect(find.text('Thẻ ôn theo nhịp học'), findsOneWidget);
    await tester.tap(find.byTooltip('Đăng xuất'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('login')), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    session.dispose();
  });
}
