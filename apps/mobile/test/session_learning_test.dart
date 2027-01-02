import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:finz_mobile/core/config.dart';
import 'package:finz_mobile/core/api_client.dart';
import 'package:finz_mobile/core/session.dart';
import 'package:finz_mobile/core/token_store.dart';
import 'package:finz_mobile/onboarding.dart';
import 'package:finz_mobile/shell/session_learning.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'onboarding_test.dart' as fixtures;

void main() {
  test('authenticated onboarding preserves safe 422 fields and locks stale revision writes', () async {
    var status = 422;
    final auth = SessionController(
      api: ApiClient(
        config: ApiConfig(baseUrl: 'https://api.example.test'),
        httpClient: MockClient((request) async {
          final path = request.url.path;
          if (path.endsWith('/login')) {
            return http.Response(
              jsonEncode({
                'accessToken': 'synthetic-access',
                'refreshToken': 'synthetic-refresh',
                'tokenType': 'Bearer',
                'expiresIn': 600,
              }),
              200,
            );
          }
          if (path == '/api/auth/me') {
            return http.Response(
              jsonEncode({'id': 'A', 'displayName': 'Learner', 'role': 'user'}),
              200,
            );
          }
          if (request.method == 'GET') {
            return http.Response(jsonEncode(fixtures.snapshot()), 200);
          }
          return http.Response(
            jsonEncode({
              'code': status == 422 ? 'INVALID_ONBOARDING' : 'STALE_REVISION',
              'message': 'do not display',
              'correlationId': '62a715c8-91ce-47bf-815c-f257e03368cb',
              'errors': [
                {'field': 'answers.Q04', 'code': 'invalid'},
                {'field': 'private-untrusted-data', 'code': 'invalid'},
              ],
            }),
            status,
          );
        }),
      ),
      store: MemoryTokenStore(),
    );
    await auth.login('a@example.test', 'synthetic');
    final controller = OnboardingController(SessionLearningRepository(auth));
    await controller.connect(fixtures.session('A'));
    controller.choose('Q01', 'F');
    expect(await controller.save(), false);
    expect(controller.error!.fields, ['answers.Q04']);
    expect(controller.error!.code, 'INVALID_ONBOARDING');
    expect(controller.answers, {'Q01': 'F'});
    status = 409;
    expect(await controller.save(), false);
    expect(controller.error!.code, 'STALE_REVISION');
    expect(controller.conflict, true);
    expect(controller.choose('Q01', 'A'), false);
    controller.dispose();
    auth.dispose();
  });
}
