import 'dart:convert';

import 'package:http/http.dart' as http;

/// Explicit UI-development transport. It never sends network requests or accepts
/// real credentials. The payload shapes mirror the implemented Auth/health API.
class MockApiClient extends http.BaseClient {
  var _generation = 0;
  String? _access;
  String? _refresh;
  final _familyTokens = <String>{};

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
