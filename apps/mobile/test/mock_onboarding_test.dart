import 'package:flutter_test/flutter_test.dart';
import 'package:finz_mobile/core/config.dart';
import 'package:finz_mobile/core/api_client.dart';
import 'package:finz_mobile/core/mock_api.dart';

import 'onboarding_test.dart' as fixtures;

void main() {
  test('mock onboarding restores drafts, confirms all six and preserves revision on retry', () async {
    final api = ApiClient(
      config: ApiConfig(baseUrl: 'http://10.0.2.2:8080', mock: true),
      httpClient: MockApiClient(),
    );
    final login = await api.request(
      'POST',
      '/api/auth/login',
      body: {'email': 'mock@example.test', 'password': 'synthetic'},
    );
    final token = login['accessToken'] as String;
    var profile = await api.request(
      'GET',
      '/api/v1/me/learning',
      accessToken: token,
    );
    expect(profile['onboardingStatus'], 'draft');
    final body = {
      'answers': fixtures.completeAnswers,
      'onboardingVersion': '0.5',
      'revision': 0,
      'timezone': 'Asia/Ho_Chi_Minh',
      'confirm': true,
    };
    profile = await api.request(
      'PUT',
      '/api/v1/me/onboarding',
      accessToken: token,
      body: body,
    );
    expect(profile['onboardingStatus'], 'completed');
    expect(profile['profileRevision'], 1);
    expect(profile['preferredLessonCodes'], ['T05-B01', 'T03-B01', 'T01-B01']);
    expect(profile['mastery'], null);
    expect(
      (await api.request(
        'PUT',
        '/api/v1/me/onboarding',
        accessToken: token,
        body: body,
      ))['profileRevision'],
      1,
    );
    expect(
      (await api.request(
        'GET',
        '/api/v1/me/learning',
        accessToken: token,
      ))['answers'],
      fixtures.completeAnswers,
    );
    api.close();
  });
}
