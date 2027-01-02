import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'config.dart';

class ApiException implements Exception {
  const ApiException(
    this.code, {
    this.status,
    this.correlationId,
    this.fields = const [],
  });
  final String code;
  final int? status;
  final String? correlationId;
  final List<String> fields;

  String get message => switch (code) {
    'TIMEOUT' => 'Kết nối quá thời gian. Vui lòng thử lại.',
    'NETWORK_ERROR' => 'Không thể kết nối máy chủ. Kiểm tra mạng của bạn.',
    'INVALID_CREDENTIALS' || 'SESSION_ENDED' =>
      'Phiên đăng nhập đã kết thúc hoặc thông tin đăng nhập chưa đúng.',
    'FORBIDDEN' => 'Bạn không có quyền thực hiện thao tác này.',
    'INVALID_REQUEST' => 'Thông tin chưa hợp lệ. Vui lòng kiểm tra lại.',
    'INVALID_RESPONSE' => 'Máy chủ trả dữ liệu chưa hợp lệ.',
    _ => 'Chưa thể hoàn tất thao tác. Vui lòng thử lại sau.',
  };

  @override
  String toString() => 'ApiException($code, status: $status)';
}

class ApiClient {
  ApiClient({required this.config, required http.Client httpClient})
    : _http = httpClient;

  final ApiConfig config;
  final http.Client _http;

  Future<Map<String, dynamic>> request(
    String method,
    String path, {
    Map<String, dynamic>? body,
    String? accessToken,
  }) async {
    final relative = Uri.parse(path);
    if (!path.startsWith('/api/') ||
        relative.hasAuthority ||
        relative.hasScheme ||
        path.contains('..')) {
      throw ArgumentError('Only same-origin API paths are allowed.');
    }
    final uri = config.baseUri.resolveUri(relative);
    final attempts = method == 'GET' ? 2 : 1;
    for (var attempt = 0; attempt < attempts; attempt++) {
      final abort = Completer<void>();
      try {
        final request = http.AbortableRequest(
          method,
          uri,
          abortTrigger: abort.future,
        )..headers['Accept'] = 'application/json';
        if (body != null) {
          request.headers['Content-Type'] = 'application/json';
          request.body = jsonEncode(body);
        }
        if (accessToken != null) {
          request.headers['Authorization'] = 'Bearer $accessToken';
        }
        final response =
            await (() async {
              final streamed = await _http.send(request);
              return http.Response.fromStream(streamed);
            })().timeout(
              config.timeout,
              onTimeout: () {
                abort.complete();
                throw const ApiException('TIMEOUT');
              },
            );
        if (response.statusCode >= 500 && attempt + 1 < attempts) continue;
        if (response.statusCode < 200 || response.statusCode >= 300) {
          Map<String, dynamic> error = {};
          try {
            final decoded = jsonDecode(response.body);
            if (decoded is Map<String, dynamic>) error = decoded;
          } on FormatException {
            /* Never expose raw server content. */
          }
          final rawCode = error['code'];
          const codes = {
            'INVALID_CREDENTIALS',
            'FORBIDDEN',
            'INVALID_REQUEST',
            'INVALID_CHALLENGE',
            'NOT_FOUND',
            'CONFLICT',
            'INVALID_ONBOARDING',
            'STALE_REVISION',
            'INTERNAL_ERROR',
            'SERVICE_UNAVAILABLE',
          };
          final code = response.statusCode == 401
              ? 'INVALID_CREDENTIALS'
              : response.statusCode == 403
              ? 'FORBIDDEN'
              : codes.contains(rawCode)
              ? rawCode as String
              : 'HTTP_ERROR';
          final correlation = error['correlationId'];
          final validId =
              correlation is String &&
              RegExp(r'^[0-9a-fA-F-]{36}$').hasMatch(correlation);
          throw ApiException(
            code,
            status: response.statusCode,
            correlationId: validId ? correlation : null,
            fields: [
              if (error['errors'] is List)
                for (final entry in error['errors'] as List)
                  if (entry is Map &&
                      entry['field'] is String &&
                      RegExp(r'^answers\.Q0[1-6]$')
                          .hasMatch(entry['field'] as String))
                    entry['field'] as String,
            ],
          );
        }
        if (response.statusCode == 204) return {};
        try {
          final data = jsonDecode(response.body);
          if (data is Map<String, dynamic>) return data;
        } on FormatException {
          /* Return a stable client error below. */
        }
        throw const ApiException('INVALID_RESPONSE');
      } on ApiException catch (e) {
        if (e.code == 'TIMEOUT' && attempt + 1 < attempts) continue;
        rethrow;
      } on http.ClientException {
        if (attempt + 1 < attempts) continue;
        throw const ApiException('NETWORK_ERROR');
      }
    }
    throw const ApiException('NETWORK_ERROR');
  }

  void close() => _http.close();
}
