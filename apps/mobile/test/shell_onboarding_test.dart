import 'dart:convert';

import 'package:finz_mobile/core/api_client.dart';
import 'package:finz_mobile/core/config.dart';
import 'package:finz_mobile/core/session.dart';
import 'package:finz_mobile/core/token_store.dart';
import 'package:finz_mobile/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'onboarding_test.dart' as fixtures;
import 'onboarding_actions.dart';

void main() {
  testWidgets(
    'authenticated shell enters onboarding and refresh preserves unsaved answers',
    (tester) async {
      var account = 0;
      final session = SessionController(
        api: ApiClient(
          config: ApiConfig(baseUrl: 'http://10.0.2.2:8080'),
          httpClient: MockClient((request) async {
            final path = request.url.path;
            Object body;
            if (path.endsWith('/login')) account++;
            if (path.endsWith('/logout')) return http.Response('', 204);
            if (path.endsWith('/login') || path.endsWith('/refresh')) {
              body = {
                'accessToken': 'access-$account',
                'refreshToken': 'refresh-$account',
                'expiresIn': 600,
                'tokenType': 'Bearer',
              };
            } else if (path == '/api/auth/me') {
              body = {
                'id': 'account-$account',
                'displayName': 'Learner',
                'role': 'user',
              };
            } else if (path == '/api/v1/me/learning') {
              body = fixtures.snapshot();
            } else {
              return http.Response('{}', 404);
            }
            return http.Response(jsonEncode(body), 200);
          }),
        ),
        store: MemoryTokenStore(),
      );
      await tester.pumpWidget(FinzApp(session: session));
      await tester.pumpAndSettle();
      await session.login('a@example.test', 'synthetic');
      await tester.pumpAndSettle();
      expect(find.text('Độ tuổi của bạn là?'), findsOneWidget);
      await tapOnboarding(tester, find.byKey(const ValueKey('Q01-F')));
      await tester.pump();
      await session.refresh();
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.check_circle), findsOneWidget);
      await tester.drag(find.byType(ListView), const Offset(0, 1000));
      await tester.pumpAndSettle();
      expect(find.text('Độ tuổi của bạn là?'), findsOneWidget);
      await tester.tap(find.byTooltip('Đăng xuất'));
      await tester.pumpAndSettle();
      expect(session.isAuthenticated, false);
      expect(find.byKey(const Key('login')), findsOneWidget);
      expect(find.text('Độ tuổi của bạn là?'), findsNothing);
      await session.login('b@example.test', 'synthetic');
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.check_circle), findsNothing);
      expect(find.text('Độ tuổi của bạn là?'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      session.dispose();
    },
  );
}
