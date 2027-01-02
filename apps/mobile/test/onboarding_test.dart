import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:finz_mobile/onboarding.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> snapshot({
  Map<String, dynamic>? answers,
  int revision = 0,
  bool complete = false,
  int xp = 0,
}) => {
  'profileRevision': revision,
  'onboardingVersion': '0.5',
  'ruleVersion': '0.4',
  'timezone': 'Asia/Ho_Chi_Minh',
  'onboardingStatus': complete ? 'completed' : 'draft',
  'answers': answers ?? {},
  'goals': [],
  'topicQueue': ['T01'],
  'preferredLessonCodes': ['T01-B01'],
  'ageGroup': null,
  'role': null,
  'moneySource': null,
  'selfLevel': null,
  'introductionStyle': null,
  'dailyTimeCode': null,
  'declaredPace': null,
  'effectivePace': 'flex',
  'paceSource': 'declared',
  'mastery': null,
  'evidenceFamilyCount': 0,
  'xpTotal': xp,
  'badges': [],
  'lessonProgress': [
    {'lessonCode': 'T01-B01', 'status': 'in_progress'},
  ],
  'featureFlags': {
    'learningEnabled': true,
    'simulationEnabled': false,
    'reviewEnabled': false,
    'autoPace': false,
    'legacyQuiz': false,
  },
};
final completeAnswers = <String, dynamic>{
  'Q01': 'F',
  'Q02': 'B',
  'Q03': 'F',
  'Q04': ['B', 'A'],
  'Q05': 'D',
  'Q06': 'A',
};
AuthenticatedSession session(String account) => AuthenticatedSession(
  accountId: account,
  origin: Uri.parse('https://api.example.test'),
  accessToken: 'token-$account',
);

class MemoryApi implements LearningRepository {
  final data = <String, Map<String, dynamic>>{};
  final saves = <Map<String, dynamic>>[];
  ApiFailure? failure;
  Completer<LearningSnapshot>? pending;
  @override
  Future<LearningSnapshot> load(AuthenticatedSession session) async =>
      pending != null
      ? pending!.future
      : LearningSnapshot.fromJson(data[session.accountId] ?? snapshot());
  @override
  Future<LearningSnapshot> save(
    AuthenticatedSession session,
    Map<String, dynamic> request,
  ) async {
    saves.add(request);
    if (failure != null) throw failure!;
    final next = snapshot(
      answers: Map<String, dynamic>.from(request['answers'] as Map),
      revision: (request['revision'] as int) + 1,
      complete: request['confirm'] == true,
      xp: 42,
    );
    data[session.accountId] = next;
    return LearningSnapshot.fromJson(next);
  }
}

void main() {
  test(
    'ordered goals block third; refusal and self report never infer mastery',
    () async {
      final c = OnboardingController(MemoryApi());
      await c.connect(session('A'));
      c.choose('Q04', 'B');
      c.choose('Q04', 'A');
      expect(c.choose('Q04', 'C'), false);
      expect(c.answers['Q04'], ['B', 'A']);
      for (final e in completeAnswers.entries.where((e) => e.key != 'Q04')) {
        c.choose(e.key, e.value as String);
      }
      expect(c.isComplete, true);
      expect(c.profile!.mastery, null);
      expect(await c.save(confirm: true), true);
      expect(c.profile!.completed, true);
    },
  );
  test(
    'draft restore after restart is server scoped, logout clears profile',
    () async {
      final api = MemoryApi();
      final a = session('A');
      final c = OnboardingController(api);
      await c.connect(a);
      c.choose('Q01', 'F');
      await c.save();
      c.logout();
      expect(c.profile, null);
      expect(c.answers, isEmpty);
      await c.connect(session('B'));
      expect(c.answers, isEmpty);
      expect(c.profile!.xpTotal, 0);
      await c.connect(a);
      expect(c.answers, {'Q01': 'F'});
      final restarted = OnboardingController(api);
      await restarted.connect(a);
      expect(restarted.answers, {'Q01': 'F'});
    },
  );
  test('late old-account load cannot replace new-account state', () async {
    final api = MemoryApi();
    final pending = Completer<LearningSnapshot>();
    api.pending = pending;
    final c = OnboardingController(api);
    final old = c.connect(session('A'));
    api.pending = null;
    await c.connect(session('B'));
    pending.complete(
      LearningSnapshot.fromJson(snapshot(answers: completeAnswers, xp: 999)),
    );
    await old;
    expect(c.session!.accountId, 'B');
    expect(c.answers, isEmpty);
    expect(c.profile!.xpTotal, 0);
  });
  test(
    'validation preserves edits for retry; conflict requires explicit reload',
    () async {
      final api = MemoryApi();
      final c = OnboardingController(api);
      await c.connect(session('A'));
      c.choose('Q01', 'F');
      api.failure = const ApiFailure(
        422,
        'INVALID_ONBOARDING',
        fields: ['answers.Q04'],
      );
      expect(await c.save(), false);
      expect(c.answers['Q01'], 'F');
      expect(c.error!.fields, ['answers.Q04']);
      api.failure = const ApiFailure(409, 'STALE_REVISION');
      await c.save();
      final count = api.saves.length;
      api.failure = null;
      expect(await c.save(), false);
      expect(api.saves.length, count);
      await c.reload();
      expect(c.conflict, false);
      expect(c.answers, isEmpty);
    },
  );
  test(
    'editing goals sends only onboarding fields and retains server history',
    () async {
      final api = MemoryApi();
      api.data['A'] = snapshot(
        answers: completeAnswers,
        complete: true,
        xp: 42,
        revision: 7,
      );
      final c = OnboardingController(api);
      await c.connect(session('A'));
      c.choose('Q04', 'B');
      c.choose('Q04', 'C');
      expect(await c.save(confirm: true), true);
      expect(api.saves.single, {
        'answers': {
          'Q01': 'F',
          'Q02': 'B',
          'Q03': 'F',
          'Q04': ['A', 'C'],
          'Q05': 'D',
          'Q06': 'A',
        },
        'revision': 7,
        'onboardingVersion': '0.5',
        'timezone': 'Asia/Ho_Chi_Minh',
        'confirm': true,
      });
      expect(c.profile!.xpTotal, 42);
      expect(c.profile!.lessonProgress, isNotEmpty);
      expect(c.profile!.mastery, null);
    },
  );
  test(
    'legacy completed profile uses server fallback without adding answers',
    () async {
      final api = MemoryApi();
      api.data['A'] = snapshot(answers: {'Q06': 'E'}, complete: true);
      final c = OnboardingController(api);
      await c.connect(session('A'));
      expect(c.profile!.preferredLessonCodes, ['T01-B01']);
      expect(c.answers, {'Q06': 'E'});
      expect(c.profile!.mastery, null);
    },
  );
  test(
    'HTTP sends bearer and versioned paths and surfaces field errors',
    () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      final requests = <String>[];
      final bodies = <Map<String, dynamic>>[];
      final sub = server.listen((request) async {
        requests.add('${request.method} ${request.uri.path}');
        expect(request.headers.value('authorization'), 'Bearer secret');
        request.response.headers.contentType = ContentType.json;
        if (request.method == 'GET') {
          request.response.write(jsonEncode(snapshot()));
        } else {
          bodies.add(
            jsonDecode(await utf8.decoder.bind(request).join())
                as Map<String, dynamic>,
          );
          request.response.statusCode = 422;
          request.response.write(
            jsonEncode({
              'code': 'INVALID_ONBOARDING',
              'message': 'invalid',
              'correlationId': 'trace',
              'errors': [
                {'field': 'answers.Q04', 'code': 'invalid'},
              ],
            }),
          );
        }
        await request.response.close();
      });
      final api = HttpLearningRepository();
      final s = AuthenticatedSession(
        accountId: 'A',
        origin: Uri.parse('http://127.0.0.1:${server.port}'),
        accessToken: 'secret',
      );
      await api.load(s);
      try {
        await api.save(s, {
          'answers': {
            'Q04': ['B', 'A'],
          },
          'confirm': false,
        });
        fail('must throw');
      } on ApiFailure catch (e) {
        expect(e.status, 422);
        expect(e.fields, ['answers.Q04']);
        expect(e.toString(), isNot(contains('secret')));
      }
      expect(requests, [
        'GET /api/v1/me/learning',
        'PUT /api/v1/me/onboarding',
      ]);
      expect(bodies.single['answers'], {
        'Q04': ['B', 'A'],
      });
      api.close();
      await sub.cancel();
      await server.close(force: true);
    },
  );
  test(
    'late save success and failure after logout never restore old profile',
    () async {
      for (final failResponse in [false, true]) {
        final api = DelayedSaveApi();
        final c = OnboardingController(api);
        await c.connect(session('A'));
        c.choose('Q01', 'F');
        final save = c.save();
        c.logout();
        await c.connect(session('B'));
        if (failResponse) {
          api.response.completeError(const ApiFailure(409, 'STALE_REVISION'));
        } else {
          api.response.complete(
            LearningSnapshot.fromJson(
              snapshot(answers: completeAnswers, complete: true, xp: 999),
            ),
          );
        }
        expect(await save, false);
        expect(c.session!.accountId, 'B');
        expect(c.profile!.xpTotal, 0);
        expect(c.answers, isEmpty);
        expect(c.error, null);
        expect(c.conflict, false);
        expect(c.busy, false);
      }
    },
  );
  test(
    'network failure retries same revision without declaring completion',
    () async {
      final api = MemoryApi();
      final c = OnboardingController(api);
      await c.connect(session('A'));
      for (final e in completeAnswers.entries) {
        if (e.value is List) {
          for (final code in e.value as List) {
            c.choose(e.key, code as String);
          }
        } else {
          c.choose(e.key, e.value as String);
        }
      }
      api.failure = const ApiFailure(0, 'NETWORK_ERROR');
      expect(await c.save(confirm: true), false);
      expect(c.profile!.completed, false);
      expect(c.answers['Q04'], ['B', 'A']);
      api.failure = null;
      expect(await c.save(confirm: true), true);
      expect(api.saves[0], api.saves[1]);
    },
  );

  test('malformed HTTP200 answers are invalid responses and preserve profile and edits', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    var response = snapshot();
    final sub = server.listen((request) async {
      await request.drain<void>();
      request.response.headers.contentType = ContentType.json;
      request.response.write(jsonEncode(response));
      await request.response.close();
    });
    final api = HttpLearningRepository();
    addTearDown(() async {
      api.close();
      await sub.cancel();
      await server.close(force: true);
    });
    final s = AuthenticatedSession(
      accountId: 'A',
      origin: Uri.parse('http://127.0.0.1:${server.port}'),
      accessToken: 'fake',
    );
    final c = OnboardingController(api);
    await c.connect(s);
    final original = c.profile;
    c.choose('Q01', 'F');
    final malformed = <Map<String, dynamic>>[
      {
        'Q04': [1],
      },
      {'Q04': 'A'},
      {'Q07': 'A'},
      {'Q01': 'Z'},
      {'Q02': 'F'},
      {'Q03': null},
      {'Q05': 'AA'},
      {'Q06': 1},
      {
        'Q04': ['B', 'B'],
      },
      {
        'Q04': ['A', 'B', 'C'],
      },
      {
        'Q04': ['Z'],
      },
    ];
    for (final answers in malformed) {
      response = snapshot(
        answers: answers,
        complete: true,
        revision: 999,
        xp: 999,
      );
      await expectLater(
        api.load(s),
        throwsA(
          isA<ApiFailure>().having((e) => e.code, 'code', 'INVALID_RESPONSE'),
        ),
      );
      await c.reload();
      expect(c.error!.code, 'INVALID_RESPONSE');
      expect(identical(c.profile, original), true);
      expect(c.answers, {'Q01': 'F'});
      expect(c.profile!.completed, false);
      expect(await c.save(), false);
      expect(c.error!.code, 'INVALID_RESPONSE');
      expect(identical(c.profile, original), true);
      expect(c.answers, {'Q01': 'F'});
      expect(c.busy, false);
    }
    response = snapshot(answers: {'Q04': []});
    await c.reload();
    expect(c.error, null);
    expect(c.answers, {'Q04': []});
  });
  test('remote plaintext and credential/non-origin URLs rejected', () {
    for (final url in [
      'http://example.com',
      'https://user:pass@example.com',
      'https://api.test/path',
      'https://api.test?token=bad',
    ]) {
      expect(
        () => AuthenticatedSession(
          accountId: 'A',
          origin: Uri.parse(url),
          accessToken: 'token',
        ),
        throwsArgumentError,
      );
    }
  });
}

class DelayedSaveApi extends MemoryApi {
  final response = Completer<LearningSnapshot>();
  @override
  Future<LearningSnapshot> save(
    AuthenticatedSession session,
    Map<String, dynamic> request,
  ) => response.future;
}
