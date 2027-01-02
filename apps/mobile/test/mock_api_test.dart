import 'dart:convert';

import 'package:finz_mobile/core/api_client.dart';
import 'package:finz_mobile/core/config.dart';
import 'package:finz_mobile/core/mock_api.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('reviewed mock health matches implemented Spring DTO', () async {
    final api = ApiClient(
      config: ApiConfig(baseUrl: 'http://10.0.2.2:8080', mock: true),
      httpClient: MockApiClient(),
    );
    final health = await api.request('GET', '/api/health');
    expect(health['status'], 'UP');
    expect(health['service'], 'finz-api');
    expect(health['architecture'], 'modular-monolith');
    expect(health['modules'], contains('identity'));
  });

  test(
    'mock supports exact auth shapes, rotation, replay and logout',
    () async {
      final api = ApiClient(
        config: ApiConfig(baseUrl: 'http://10.0.2.2:8080', mock: true),
        httpClient: MockApiClient(),
      );
      final login = await api.request(
        'POST',
        '/api/auth/login',
        body: {'email': 'test@example.test', 'password': 'mock-input'},
      );
      expect(login.keys.toSet(), {
        'accessToken',
        'refreshToken',
        'tokenType',
        'expiresIn',
      });
      final me = await api.request(
        'GET',
        '/api/auth/me',
        accessToken: login['accessToken'],
      );
      expect(me['role'], 'user');
      final rotated = await api.request(
        'POST',
        '/api/auth/refresh',
        body: {'refreshToken': login['refreshToken']},
      );
      expect(rotated['refreshToken'], isNot(login['refreshToken']));
      await expectLater(
        api.request(
          'POST',
          '/api/auth/refresh',
          body: {'refreshToken': login['refreshToken']},
        ),
        throwsA(isA<ApiException>().having((e) => e.status, 'status', 401)),
      );
      await expectLater(
        api.request('GET', '/api/auth/me', accessToken: rotated['accessToken']),
        throwsA(isA<ApiException>()),
      );
      await api.request(
        'POST',
        '/api/auth/logout',
        body: {'refreshToken': rotated['refreshToken']},
      );
    },
  );
  test(
    'mock error envelope and unknown logout match backend contract',
    () async {
      final transport = MockApiClient();
      final missing = await transport.get(
        Uri.parse('http://localhost/api/not-found'),
      );
      expect(jsonDecode(missing.body).keys.toSet(), {
        'code',
        'message',
        'correlationId',
        'errors',
      });
      final api = ApiClient(
        config: ApiConfig(baseUrl: 'http://10.0.2.2:8080', mock: true),
        httpClient: transport,
      );
      final login = await api.request(
        'POST',
        '/api/auth/login',
        body: {'email': 'test@example.test', 'password': 'mock-input'},
      );
      await api.request(
        'POST',
        '/api/auth/logout',
        body: {'refreshToken': 'unknown'},
      );
      final me = await api.request(
        'GET',
        '/api/auth/me',
        accessToken: login['accessToken'],
      );
      expect(me['role'], 'user');
    },
  );
}
