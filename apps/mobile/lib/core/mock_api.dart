import 'dart:convert';

import 'package:http/http.dart' as http;

/// Explicit UI-development transport. It never sends network requests or accepts
/// real credentials. The payload shapes mirror the implemented Auth/health API.
class MockApiClient extends http.BaseClient {
  var _generation = 0;
  String? _access;
  String? _refresh;
  final _familyTokens = <String>{};
  Map<String, dynamic> _answers = {};
  var _revision = 0;
  var _completed = false;

  Map<String, dynamic> _learning() {
    const primary = {
      'A': 'T03',
      'B': 'T05',
      'C': 'T03',
      'D': 'T01',
      'E': 'T01',
      'F': 'T03',
    };
    final goals = (_answers['Q04'] as List?) ?? [];
    final topics = <String>{for (final code in goals) primary[code]!};
    if (goals.isEmpty) {
      topics.add('T01');
    } else {
      topics.addAll(['T01', 'T03', 'T05']);
    }
    return {
      'profileRevision': _revision,
      'onboardingVersion': '0.5',
      'ruleVersion': '0.4',
      'timezone': 'Asia/Ho_Chi_Minh',
      'onboardingStatus': _completed ? 'completed' : 'draft',
      'answers': _answers,
      'preferredLessonCodes': [for (final topic in topics) '$topic-B01'],
      'mastery': null,
      'evidenceFamilyCount': 0,
      'xpTotal': 0,
      'badges': <String>[],
      'lessonProgress': <Object>[],
      'effectivePace': switch (_answers['Q06']) {
        'A' => 'light',
        'E' => 'flex',
        null => null,
        _ => 'regular',
      },
      'featureFlags': {
        'learningEnabled': true,
        'simulationEnabled': false,
        'reviewEnabled': false,
        'autoPace': false,
        'legacyQuiz': false,
      },
    };
  }

  Map<String, dynamic> _rotate() {
    _generation++;
    _access = 'mock-access-$_generation';
    _refresh = 'mock-refresh-$_generation';
    _familyTokens.add(_refresh!);
    return {
      'accessToken': _access,
      'refreshToken': _refresh,
      'tokenType': 'Bearer',
      'expiresIn': 600,
    };
  }

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final String path = request.url.path;
    Map<String, dynamic> body = {};
    if (request is http.Request && request.body.isNotEmpty) {
      try {
        body = jsonDecode(request.body) as Map<String, dynamic>;
      } catch (_) {
        return _response({'code': 'INVALID_REQUEST'}, 400);
      }
    }
    if (request.method == 'POST' && path == '/api/auth/login') {
      if (body['email'] is! String ||
          body['password'] is! String ||
          !(body['email'] as String).contains('@') ||
          (body['password'] as String).isEmpty) {
        return _response({'code': 'INVALID_CREDENTIALS'}, 401);
      }
      return _response(_rotate(), 200);
    }
    if (request.method == 'POST' && path == '/api/auth/refresh') {
      if (_refresh == null || body['refreshToken'] != _refresh) {
        _access = _refresh = null;
        return _response({'code': 'INVALID_CREDENTIALS'}, 401);
      }
      return _response(_rotate(), 200);
    }
    if (request.method == 'POST' && path == '/api/auth/logout') {
      if (_familyTokens.contains(body['refreshToken'])) {
        _access = _refresh = null;
        _familyTokens.clear();
      }
      return _response({}, 204);
    }
    if (path == '/api/v1/me/learning' || path == '/api/v1/me/onboarding') {
      if (_access == null ||
          request.headers['Authorization'] != 'Bearer $_access') {
        return _response({'code': 'INVALID_CREDENTIALS'}, 401);
      }
      if (request.method == 'GET' && path.endsWith('/learning')) {
        return _response(_learning(), 200);
      }
      if (request.method == 'PUT' && path.endsWith('/onboarding')) {
        final raw = body['answers'];
        final confirm = body['confirm'];
        final revision = body['revision'];
        if (raw is! Map<String, dynamic> ||
            confirm is! bool ||
            revision is! int ||
            revision < 0 ||
            body['onboardingVersion'] != '0.5') {
          return _response({'code': 'INVALID_ONBOARDING'}, 422);
        }
        const questions = ['Q01', 'Q02', 'Q03', 'Q04', 'Q05', 'Q06'];
        if (raw.keys.any((key) => !questions.contains(key))) {
          return _response({'code': 'INVALID_ONBOARDING'}, 422);
        }
        for (final key in questions) {
          if (!raw.containsKey(key)) {
            if (confirm || _completed) {
              return _response({'code': 'INVALID_ONBOARDING'}, 422);
            }
            continue;
          }
          final value = raw[key];
          if (key == 'Q04') {
            if (value is! List ||
                value.length > 2 ||
                ((confirm || _completed) && value.isEmpty) ||
                value.toSet().length != value.length ||
                value.any(
                  (code) =>
                      code is! String || !RegExp(r'^[A-F]$').hasMatch(code),
                )) {
              return _response({'code': 'INVALID_ONBOARDING'}, 422);
            }
          } else if (value is! String ||
              !RegExp(key == 'Q01' || key == 'Q03' ? r'^[A-F]$' : r'^[A-E]$')
                  .hasMatch(value)) {
            return _response({'code': 'INVALID_ONBOARDING'}, 422);
          }
        }
        final complete = _completed || confirm;
        final normalized = <String, dynamic>{
          for (final key in questions)
            if (raw.containsKey(key)) key: raw[key],
        };
        final same =
            jsonEncode(normalized) == jsonEncode(_answers) &&
            complete == _completed;
        if (revision > _revision || (!same && revision != _revision)) {
          return _response({'code': 'STALE_REVISION'}, 409);
        }
        if (!same) {
          _answers = normalized;
          _completed = complete;
          _revision++;
        }
        return _response(_learning(), 200);
      }
    }
    if (request.method == 'GET' && path == '/api/health') {
      return _response({
        'service': 'finz-api',
        'status': 'UP',
        'architecture': 'modular-monolith',
        'modules': [
          'identity',
          'catalog',
          'learning',
          'personalization',
          'simulation',
          'admin',
        ],
      }, 200);
    }
    if (request.method == 'GET' && path == '/api/auth/me') {
      if (_access == null ||
          request.headers['Authorization'] != 'Bearer $_access') {
        return _response({'code': 'INVALID_CREDENTIALS'}, 401);
      }
      return _response({
        'id': '6cffb89e-106e-4594-b0c4-bcfc7ed06b74',
        'email': 'learner@example.test',
        'displayName': 'Người học mẫu',
        'role': 'user',
      }, 200);
    }
    return _response({'code': 'NOT_FOUND'}, 404);
  }

  http.StreamedResponse _response(Map<String, dynamic> value, int status) {
    const correlationId = '62a715c8-91ce-47bf-815c-f257e03368cb';
    final payload = status >= 400
        ? {
            ...value,
            'message': 'Request could not be completed',
            'correlationId': correlationId,
            'errors': <Map<String, String>>[],
          }
        : value;
    return http.StreamedResponse(
      Stream.value(status == 204 ? <int>[] : utf8.encode(jsonEncode(payload))),
      status,
      headers: {
        'content-type': 'application/json',
        'cache-control': 'no-store',
        'x-correlation-id': correlationId,
      },
    );
  }
}
