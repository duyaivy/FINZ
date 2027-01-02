import 'dart:async';
import 'dart:convert';

import 'package:finz_mobile/core/api_client.dart';
import 'package:finz_mobile/core/config.dart';
import 'package:finz_mobile/core/session.dart';
import 'package:finz_mobile/core/token_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

Map<String, dynamic> pair(String suffix) => {
  'accessToken': 'access-$suffix',
  'refreshToken': 'refresh-$suffix',
  'tokenType': 'Bearer',
  'expiresIn': 600,
};
Map<String, dynamic> get me => {
  'id': '6cffb89e-106e-4594-b0c4-bcfc7ed06b74',
  'email': 'learner@example.test',
  'displayName': 'Learner',
  'role': 'user',
};
http.Response jsonResponse(Map<String, dynamic> data, [int status = 200]) =>
    http.Response(jsonEncode(data), status);
ApiClient client(
  Future<http.Response> Function(http.Request) handler, {
  Duration timeout = const Duration(seconds: 1),
}) => ApiClient(
  config: ApiConfig(baseUrl: 'http://10.0.2.2:8080', timeout: timeout),
  httpClient: MockClient(handler),
);

class FailingClearStore extends MemoryTokenStore {
  bool failClear = false;
  @override
  Future<void> clear() async {
    if (failClear) throw StateError('native private diagnostic');
    await super.clear();
  }
}

class AppliedWriteFailureStore extends MemoryTokenStore {
  bool failAfterWrite = false;
  bool failClear = false;

  @override
  Future<void> write(TokenPair value) async {
    await super.write(value);
    if (failAfterWrite) {
      failClear = true;
      throw StateError('native write acknowledgement failed');
    }
  }

  @override
  Future<void> clear() async {
    if (failClear) throw StateError('native deletion failed');
    await super.clear();
  }
}

void main() {
  for (final operation in ['login', 'refresh']) {
    test(
      '$operation storage failure revokes a pair that remains on device',
      () async {
        final store = AppliedWriteFailureStore();
        var revoked = false;
        var logouts = 0;
        final api = client((request) async {
          if (request.url.path.endsWith('/logout')) {
            expect(jsonDecode(request.body)['refreshToken'], 'refresh-issued');
            logouts++;
            revoked = true;
            return http.Response('', 204);
          }
          if (request.url.path.endsWith('/login') ||
              request.url.path.endsWith('/refresh')) {
            if (revoked) return http.Response('{}', 401);
            return jsonResponse(pair('issued'));
          }
          if (revoked) return http.Response('{}', 401);
          return jsonResponse(me);
        });
        final session = SessionController(api: api, store: store);
        if (operation == 'refresh') {
          store.value = TokenPair.fromJson(pair('old'));
          await session.restore();
        }
        store.failAfterWrite = true;
        if (operation == 'login') {
          await session.login('learner@example.test', 'synthetic-input');
        } else {
          await expectLater(session.refresh(), throwsA(isA<ApiException>()));
        }
        expect(session.isAuthenticated, isFalse);
        expect(session.error, contains('bảo mật'));
        expect((await store.read())!.refreshToken, 'refresh-issued');
        expect(logouts, 1);

        // A failed native delete leaves bytes behind; server revocation must
        // prevent a new controller from restoring that failed operation.
        final relaunched = SessionController(api: api, store: store);
        await relaunched.restore();
        expect(relaunched.isAuthenticated, isFalse);
      },
    );
  }
  test('config validates HTTPS, emulator debug and clean root URL', () {
    expect(ApiConfig(baseUrl: 'http://10.0.2.2:8080').baseUri.host, '10.0.2.2');
    expect(
      () => ApiConfig(baseUrl: 'http://public.example'),
      throwsArgumentError,
    );
    expect(
      () => ApiConfig(baseUrl: 'http://10.0.2.2:8080', release: true),
      throwsArgumentError,
    );
    expect(
      () => ApiConfig(baseUrl: 'https://user:pass@example.com'),
      throwsArgumentError,
    );
    expect(
      () => ApiConfig(baseUrl: 'https://example.com?token=secret'),
      throwsArgumentError,
    );
    expect(
      () => ApiConfig(baseUrl: 'https://example.com/api'),
      throwsArgumentError,
    );
    expect(
      ApiConfig(baseUrl: 'https://example.com', release: true).baseUri.scheme,
      'https',
    );
  });

  test('GET retries transient 503 once, no more', () async {
    var calls = 0;
    final api = client((r) async {
      calls++;
      return http.Response('{}', 503);
    });
    await expectLater(
      api.request('GET', '/api/health'),
      throwsA(isA<ApiException>().having((e) => e.status, 'status', 503)),
    );
    expect(calls, 2);
  });

  test('GET retries connection error and recovers with JSON', () async {
    var calls = 0;
    final api = client((r) async {
      if (++calls == 1) throw http.ClientException('private host detail');
      return jsonResponse({'status': 'ok'});
    });
    expect(await api.request('GET', '/api/health'), {'status': 'ok'});
    expect(calls, 2);
  });

  test('refresh POST timeout never retries or leaks detail', () async {
    var calls = 0;
    final api = client((r) async {
      calls++;
      await Future<void>.delayed(const Duration(milliseconds: 30));
      return jsonResponse(pair('late'));
    }, timeout: const Duration(milliseconds: 5));
    await expectLater(
      api.request(
        'POST',
        '/api/auth/refresh',
        body: {'refreshToken': 'sensitive'},
      ),
      throwsA(isA<ApiException>().having((e) => e.code, 'code', 'TIMEOUT')),
    );
    expect(calls, 1);
  });

  test('server errors are safe and correlation is retained', () async {
    final api = client(
      (r) async => jsonResponse({
        'code': 'FORBIDDEN',
        'message': 'secret database details',
        'correlationId': '62a715c8-91ce-47bf-815c-f257e03368cb',
        'errors': [],
      }, 403),
    );
    try {
      await api.request('GET', '/api/auth/me');
      fail('must throw');
    } on ApiException catch (e) {
      expect(e.code, 'FORBIDDEN');
      expect(e.correlationId, '62a715c8-91ce-47bf-815c-f257e03368cb');
      expect(e.toString(), isNot(contains('secret')));
    }
  });

  test('malformed JSON and cross-origin paths fail safely', () async {
    final api = client((r) async => http.Response('not-json', 200));
    await expectLater(
      api.request('GET', '/api/health'),
      throwsA(
        isA<ApiException>().having((e) => e.code, 'code', 'INVALID_RESPONSE'),
      ),
    );
    await expectLater(
      api.request('GET', 'https://evil.example/api/health'),
      throwsArgumentError,
    );
    await expectLater(
      api.request('GET', '//evil.example/api/health'),
      throwsArgumentError,
    );
  });

  test(
    'secure storage persists pair atomically and clears only its namespace',
    () async {
      FlutterSecureStorage.setMockInitialValues({'unrelated': 'keep'});
      final store = SecureTokenStore(namespace: 'unit-test');
      await store.write(TokenPair.fromJson(pair('one')));
      expect((await store.read())!.refreshToken, 'refresh-one');
      expect((await const FlutterSecureStorage().readAll()).length, 2);
      await store.clear();
      expect(await store.read(), isNull);
      expect(await const FlutterSecureStorage().read(key: 'unrelated'), 'keep');
    },
  );

  test('secure store corrupt state cannot restore a session', () async {
    FlutterSecureStorage.setMockInitialValues({
      'finz.session.unit-test': 'broken',
    });
    final store = SecureTokenStore(namespace: 'unit-test');
    expect(await store.read(), isNull);
    expect(
      await const FlutterSecureStorage().read(key: 'finz.session.unit-test'),
      isNull,
    );
  });

  test('login uses exact contract and authoritative me response', () async {
    final store = MemoryTokenStore();
    final api = client((r) async {
      if (r.url.path.endsWith('/login')) {
        expect(jsonDecode(r.body), {
          'email': 'learner@example.test',
          'password': 'typed-password',
        });
        return jsonResponse(pair('one'));
      }
      expect(r.headers['authorization'], 'Bearer access-one');
      return jsonResponse(me);
    });
    final session = SessionController(api: api, store: store);
    await session.login('learner@example.test', 'typed-password');
    expect(session.isAuthenticated, isTrue);
    expect(session.user!['role'], 'user');
    expect((await store.read())!.refreshToken, 'refresh-one');
  });

  test(
    'concurrent expired requests share one refresh and retry once',
    () async {
      var refreshes = 0;
      final store = MemoryTokenStore()..value = TokenPair.fromJson(pair('old'));
      final gate = Completer<void>();
      final api = client((r) async {
        if (r.url.path.endsWith('/refresh')) {
          refreshes++;
          await gate.future;
          return jsonResponse(pair('new'));
        }
        if (r.headers['authorization'] == 'Bearer access-old') {
          return jsonResponse({'code': 'INVALID_CREDENTIALS'}, 401);
        }
        return jsonResponse(me);
      });
      final session = SessionController(api: api, store: store);
      final restore = session.restore();
      await Future<void>.delayed(Duration.zero);
      final second = session.request('GET', '/api/auth/me');
      await Future<void>.delayed(Duration.zero);
      gate.complete();
      await Future.wait([restore, second]);
      expect(refreshes, 1);
      expect(session.isAuthenticated, isTrue);
      expect((await store.read())!.refreshToken, 'refresh-new');
    },
  );

  test('late 401 uses new token without a second refresh', () async {
    var refreshes = 0;
    var oldCalls = 0;
    final delayed401 = Completer<http.Response>();
    final store = MemoryTokenStore()..value = TokenPair.fromJson(pair('old'));
    final api = client((r) async {
      if (r.url.path.endsWith('/refresh')) {
        refreshes++;
        return jsonResponse(pair('new'));
      }
      if (r.headers['authorization'] == 'Bearer access-old') {
        if (++oldCalls == 2) return delayed401.future;
        return jsonResponse(me);
      }
      return jsonResponse(me);
    });
    final session = SessionController(api: api, store: store);
    await session.restore();
    final delayed = session.request('GET', '/api/auth/me');
    await Future<void>.delayed(Duration.zero);
    // Expire another request first, while the first old response is delayed.
    oldCalls = 0;
    // A separate force-refresh preserves the same single-flight path used by 401.
    await session.refresh();
    delayed401.complete(jsonResponse({'code': 'INVALID_CREDENTIALS'}, 401));
    await delayed;
    expect(refreshes, 1);
  });

  test('refresh rejection clears secure session and is not retried', () async {
    var refreshes = 0;
    final store = MemoryTokenStore()..value = TokenPair.fromJson(pair('old'));
    final api = client((r) async {
      if (r.url.path.endsWith('/refresh')) refreshes++;
      return jsonResponse({'code': 'INVALID_CREDENTIALS'}, 401);
    });
    final session = SessionController(api: api, store: store);
    await session.restore();
    expect(session.isAuthenticated, isFalse);
    expect(await store.read(), isNull);
    expect(refreshes, 1);
  });

  test(
    'ambiguous refresh network outcome clears session without retry',
    () async {
      var refreshes = 0;
      final store = MemoryTokenStore()..value = TokenPair.fromJson(pair('old'));
      final api = client((r) async {
        if (r.url.path.endsWith('/refresh')) {
          refreshes++;
          throw http.ClientException('private detail');
        }
        return jsonResponse({'code': 'INVALID_CREDENTIALS'}, 401);
      });
      final session = SessionController(api: api, store: store);
      await session.restore();
      expect(session.isAuthenticated, isFalse);
      expect(await store.read(), isNull);
      expect(refreshes, 1);
      expect(session.error, isNot(contains('private')));
    },
  );

  test('403 never refreshes or silently upgrades a role', () async {
    var refreshes = 0;
    final store = MemoryTokenStore()..value = TokenPair.fromJson(pair('one'));
    final api = client((r) async {
      if (r.url.path.endsWith('/me')) return jsonResponse(me);
      if (r.url.path.endsWith('/refresh')) refreshes++;
      return jsonResponse({'code': 'FORBIDDEN'}, 403);
    });
    final session = SessionController(api: api, store: store);
    await session.restore();
    await expectLater(
      session.request('GET', '/api/admin/users'),
      throwsA(isA<ApiException>()),
    );
    expect(session.user!['role'], 'user');
    expect(refreshes, 0);
    expect(session.isAuthenticated, isTrue);
  });

  test('logout clears locally even when server is offline', () async {
    final store = MemoryTokenStore()..value = TokenPair.fromJson(pair('one'));
    var logoutCalls = 0;
    final api = client((r) async {
      if (r.url.path.endsWith('/logout')) {
        logoutCalls++;
        throw http.ClientException('offline');
      }
      return jsonResponse(me);
    });
    final session = SessionController(api: api, store: store);
    await session.restore();
    await session.logout();
    expect(session.isAuthenticated, isFalse);
    expect(await store.read(), isNull);
    expect(logoutCalls, 1);
    expect(session.error, isNotNull);
  });

  test(
    'refresh response arriving after logout cannot resurrect credentials',
    () async {
      final pending = Completer<http.Response>();
      final store = MemoryTokenStore()..value = TokenPair.fromJson(pair('old'));
      final api = client((r) async {
        if (r.url.path.endsWith('/refresh')) return pending.future;
        if (r.url.path.endsWith('/logout')) return http.Response('', 204);
        return jsonResponse(me);
      });
      final session = SessionController(api: api, store: store);
      await session.restore();
      final refresh = session.refresh();
      await Future<void>.delayed(Duration.zero);
      await session.logout();
      pending.complete(jsonResponse(pair('late')));
      await expectLater(refresh, throwsA(isA<ApiException>()));
      expect(await store.read(), isNull);
      expect(session.isAuthenticated, isFalse);
    },
  );
  test('new login does not share an older session refresh task', () async {
    var refreshes = 0;
    final pending = Completer<http.Response>();
    final store = MemoryTokenStore()..value = TokenPair.fromJson(pair('old'));
    final api = client((r) async {
      if (r.url.path.endsWith('/login')) return jsonResponse(pair('login'));
      if (r.url.path.endsWith('/logout')) return http.Response('', 204);
      if (r.url.path.endsWith('/refresh')) {
        refreshes++;
        if (refreshes == 1) return pending.future;
        return jsonResponse(pair('new-session'));
      }
      return jsonResponse(me);
    });
    final session = SessionController(api: api, store: store);
    await session.restore();
    final oldRefresh = session.refresh();
    final oldCheck = expectLater(oldRefresh, throwsA(isA<ApiException>()));
    await Future<void>.delayed(Duration.zero);
    await session.logout();
    await session.login('new@example.test', 'new-input');
    final fresh = session.refresh();
    final freshCheck = expectLater(
      fresh,
      completion(
        isA<TokenPair>().having(
          (t) => t.refreshToken,
          'refresh',
          'refresh-new-session',
        ),
      ),
    );
    pending.complete(jsonResponse(pair('old-response')));
    await Future.wait([oldCheck, freshCheck]);
    expect(refreshes, 2);
    expect(session.isAuthenticated, isTrue);
  });

  test('retried response after logout cannot return private data', () async {
    var requests = 0;
    final retry = Completer<http.Response>();
    final store = MemoryTokenStore()..value = TokenPair.fromJson(pair('old'));
    final api = client((r) async {
      if (r.url.path.endsWith('/refresh')) return jsonResponse(pair('new'));
      if (r.url.path.endsWith('/logout')) return http.Response('', 204);
      if (r.url.path.endsWith('/me')) return jsonResponse(me);
      requests++;
      if (requests == 1) return http.Response('{}', 401);
      return retry.future;
    });
    final session = SessionController(api: api, store: store);
    await session.restore();
    final request = session.request('GET', '/api/private');
    final check = expectLater(request, throwsA(isA<ApiException>()));
    while (requests < 2) {
      await Future<void>.delayed(Duration.zero);
    }
    await session.logout();
    retry.complete(jsonResponse({'private': 'data'}));
    await check;
  });
  test(
    'native deletion error cannot trap app busy or skip server logout',
    () async {
      var logouts = 0;
      final store = FailingClearStore()
        ..value = TokenPair.fromJson(pair('one'));
      final api = client((r) async {
        if (r.url.path.endsWith('/logout')) {
          logouts++;
          return http.Response('', 204);
        }
        return jsonResponse(me);
      });
      final session = SessionController(api: api, store: store);
      await session.restore();
      store.failClear = true;
      await session.logout();
      expect(session.isAuthenticated, isFalse);
      expect(logouts, 1);
      expect(session.error, contains('bảo mật'));
      expect(session.error, isNot(contains('private')));
      await session.login('test@example.test', 'typed-input');
      expect(session.busy, isFalse);
      expect(session.isAuthenticated, isFalse);
    },
  );
  test(
    'late initial 401 from old login cannot replay with new login bearer',
    () async {
      final delayed = Completer<http.Response>();
      var privateCalls = 0;
      final store = MemoryTokenStore()..value = TokenPair.fromJson(pair('old'));
      final api = client((r) async {
        if (r.url.path.endsWith('/login')) return jsonResponse(pair('new'));
        if (r.url.path.endsWith('/logout')) return http.Response('', 204);
        if (r.url.path.endsWith('/private')) {
          privateCalls++;
          return delayed.future;
        }
        return jsonResponse(me);
      });
      final session = SessionController(api: api, store: store);
      await session.restore();
      final request = session.request(
        'POST',
        '/api/private',
        body: {'operation': 'old-account'},
      );
      final checked = expectLater(request, throwsA(isA<ApiException>()));
      await Future<void>.delayed(Duration.zero);
      await session.logout();
      await session.login('new@example.test', 'new-input');
      delayed.complete(http.Response('{}', 401));
      await checked;
      expect(privateCalls, 1);
      expect(session.isAuthenticated, isTrue);
      expect((await store.read())!.accessToken, 'access-new');
    },
  );
}
