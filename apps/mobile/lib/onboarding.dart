import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

/// Auth host (#22) supplies this boundary. Tokens and drafts are never persisted.
class AuthenticatedSession {
  AuthenticatedSession({
    required this.accountId,
    required this.origin,
    required this.accessToken,
  }) {
    final local = [
      'localhost',
      '127.0.0.1',
      '::1',
      '10.0.2.2',
    ].contains(origin.host);
    if (accountId.trim().isEmpty ||
        accessToken.trim().isEmpty ||
        accessToken.contains(RegExp(r'[\r\n]')) ||
        origin.host.isEmpty ||
        origin.userInfo.isNotEmpty ||
        origin.hasQuery ||
        origin.hasFragment ||
        (origin.path.isNotEmpty && origin.path != '/') ||
        !(origin.scheme == 'https' ||
            (kDebugMode && local && origin.scheme == 'http'))) {
      throw ArgumentError('Phiên hoặc địa chỉ API không hợp lệ.');
    }
  }
  final String accountId;
  final Uri origin;
  final String accessToken;
}

class LearningSnapshot {
  LearningSnapshot.fromJson(Map<String, dynamic> json)
    : revision = json['profileRevision'] as int,
      completed = _status(json['onboardingStatus']),
      answers = _parseAnswers(json['answers']),
      timezone = json['timezone'] as String,
      preferredLessonCodes = List<String>.from(
        json['preferredLessonCodes'] as List,
      ),
      featureFlags = Map<String, dynamic>.from(json['featureFlags'] as Map),
      mastery = json['mastery'],
      xpTotal = json['xpTotal'] as int,
      lessonProgress = List<dynamic>.from(json['lessonProgress'] as List),
      effectivePace = json['effectivePace'] as String?;
  static Map<String, dynamic> _parseAnswers(dynamic raw) {
    if (raw is! Map) {
      throw const FormatException('Invalid answers');
    }
    final result = <String, dynamic>{};
    for (final entry in raw.entries) {
      final matching = questions.where(
        (question) => question.code == entry.key,
      );
      if (matching.isEmpty) {
        throw const FormatException('Unknown question');
      }
      final question = matching.first;
      bool validCode(dynamic value) =>
          value is String &&
          value.length == 1 &&
          value.codeUnitAt(0) >= 65 &&
          value.codeUnitAt(0) < 65 + question.options.length;
      final value = entry.value;
      if (question.code == 'Q04') {
        if (value is! List ||
            value.length > 2 ||
            !value.every(validCode) ||
            value.toSet().length != value.length) {
          throw const FormatException('Invalid goals');
        }
        result[question.code] = List<String>.from(value);
      } else {
        if (!validCode(value)) {
          throw const FormatException('Invalid answer code');
        }
        result[question.code] = value;
      }
    }
    return result;
  }

  static bool _status(dynamic value) {
    if (value != 'draft' && value != 'completed') {
      throw const FormatException('Invalid status');
    }
    return value == 'completed';
  }

  final int revision;
  final bool completed;
  final Map<String, dynamic> answers;
  final String timezone;
  final List<String> preferredLessonCodes;
  final Map<String, dynamic> featureFlags;
  final dynamic mastery;
  final int xpTotal;
  final List<dynamic> lessonProgress;
  final String? effectivePace;
}

class ApiFailure implements Exception {
  const ApiFailure(this.status, this.code, {this.fields = const []});
  final int status;
  final String code;
  final List<String> fields;
  @override
  String toString() => 'ApiFailure($status, $code)';
}

abstract interface class LearningRepository {
  Future<LearningSnapshot> load(AuthenticatedSession session);
  Future<LearningSnapshot> save(
    AuthenticatedSession session,
    Map<String, dynamic> request,
  );
}

class HttpLearningRepository implements LearningRepository {
  final HttpClient _client = HttpClient()
    ..connectionTimeout = const Duration(seconds: 15);
  @override
  Future<LearningSnapshot> load(AuthenticatedSession session) =>
      _request(session, 'GET', '/api/v1/me/learning');
  @override
  Future<LearningSnapshot> save(
    AuthenticatedSession session,
    Map<String, dynamic> request,
  ) => _request(session, 'PUT', '/api/v1/me/onboarding', request);
  Future<LearningSnapshot> _request(
    AuthenticatedSession session,
    String method,
    String path, [
    Map<String, dynamic>? body,
  ]) async {
    try {
      return await (() async {
        final request = await _client.openUrl(
          method,
          session.origin.resolve(path),
        );
        request.followRedirects = false;
        request.headers.set(
          HttpHeaders.authorizationHeader,
          'Bearer ${session.accessToken}',
        );
        request.headers.set(HttpHeaders.acceptHeader, 'application/json');
        if (body != null) {
          request.headers.contentType = ContentType.json;
          request.write(jsonEncode(body));
        }
        final response = await request.close();
        final text = await utf8.decoder.bind(response).join();
        final json = jsonDecode(text) as Map<String, dynamic>;
        if (response.statusCode < 200 || response.statusCode >= 300) {
          throw ApiFailure(
            response.statusCode,
            json['code'] as String? ?? 'HTTP_ERROR',
            fields: [
              for (final e in (json['errors'] as List? ?? []))
                if (e is Map && e['field'] is String) e['field'] as String,
            ],
          );
        }
        return LearningSnapshot.fromJson(json);
      })().timeout(const Duration(seconds: 20));
    } on ApiFailure {
      rethrow;
    } on TimeoutException {
      throw const ApiFailure(0, 'NETWORK_ERROR');
    } on IOException {
      throw const ApiFailure(0, 'NETWORK_ERROR');
    } on FormatException {
      throw const ApiFailure(0, 'INVALID_RESPONSE');
    } on TypeError {
      throw const ApiFailure(0, 'INVALID_RESPONSE');
    }
  }

  void close() => _client.close(force: true);
}

class OnboardingQuestion {
  const OnboardingQuestion(this.code, this.title, this.options);
  final String code;
  final String title;
  final List<String> options;
}

const questions = [
  OnboardingQuestion('Q01', 'Độ tuổi của bạn là?', [
    'Dưới 16 tuổi.',
    '16–17 tuổi.',
    '18–22 tuổi.',
    '23–25 tuổi.',
    'Từ 26 tuổi trở lên.',
    'Không muốn cung cấp.',
  ]),
  OnboardingQuestion('Q02', 'Hiện tại bạn đang là?', [
    'Học sinh.',
    'Sinh viên.',
    'Người đang đi làm.',
    'Người làm việc tự do.',
    'Khác.',
  ]),
  OnboardingQuestion('Q03', 'Nguồn tiền bạn sử dụng đến từ đâu?', [
    'Gia đình hoặc người thân hỗ trợ.',
    'Lương, tiền công từ công việc.',
    'Thu nhập từ làm thêm hoặc công việc theo dự án.',
    'Kết hợp nhiều nguồn.',
    'Chưa có nguồn tiền riêng.',
    'Không muốn chia sẻ.',
  ]),
  OnboardingQuestion(
    'Q04',
    'Bạn mong muốn cải thiện điều gì khi sử dụng FinZ? (Chọn tối đa 2 đáp án)',
    [
      'Quản lý thu nhập và chi tiêu hiệu quả.',
      'Kiểm soát mua sắm theo cảm xúc.',
      'Xây dựng thói quen tiết kiệm.',
      'Quản lý các khoản vay và nợ.',
      'Hiểu về bảo hiểm và quản trị rủi ro.',
      'Tìm hiểu kiến thức đầu tư.',
    ],
  ),
  OnboardingQuestion(
    'Q05',
    'Bạn đánh giá mức độ hiểu về tài chính cá nhân của mình hiện nay như thế nào?',
    [
      'Mới bắt đầu tìm hiểu.',
      'Biết một số kiến thức cơ bản.',
      'Đã có kiến thức và từng áp dụng vào thực tế.',
      'Khá tự tin và muốn nâng cao kiến thức.',
      'Chưa xác định được.',
    ],
  ),
  OnboardingQuestion(
    'Q06',
    'Bạn có thể dành bao nhiêu thời gian mỗi ngày để học cùng FinZ?',
    [
      'Dưới 5 phút.',
      '5–10 phút.',
      '11–15 phút.',
      'Trên 15 phút.',
      'Linh hoạt tùy từng ngày.',
    ],
  ),
];

class OnboardingController extends ChangeNotifier {
  OnboardingController(this.repository);
  final LearningRepository repository;
  AuthenticatedSession? session;
  LearningSnapshot? profile;
  Map<String, dynamic> answers = {};
  ApiFailure? error;
  bool busy = false;
  bool conflict = false;
  bool saved = false;
  int _generation = 0;
  bool _disposed = false;
  void _notify() {
    if (!_disposed) notifyListeners();
  }

  Map<String, dynamic> _copy(Map<String, dynamic> source) => {
    for (final e in source.entries)
      e.key: e.value is List ? List<String>.from(e.value as List) : e.value,
  };
  Future<void> connect(AuthenticatedSession next) async {
    logout();
    session = next;
    await reload();
  }

  void logout() {
    _generation++;
    session = null;
    profile = null;
    answers = {};
    error = null;
    busy = false;
    conflict = false;
    saved = false;
    _notify();
  }

  Future<void> reload() async {
    final current = session;
    if (current == null || busy) return;
    final generation = _generation;
    busy = true;
    error = null;
    _notify();
    try {
      final result = await repository.load(current);
      if (generation != _generation) return;
      profile = result;
      answers = _copy(result.answers);
      conflict = false;
      saved = true;
    } on ApiFailure catch (e) {
      if (generation == _generation) error = e;
    } finally {
      if (generation == _generation) {
        busy = false;
        _notify();
      }
    }
  }

  bool choose(String question, String code) {
    if (busy || conflict) return false;
    final matches = questions.where((q) => q.code == question);
    if (matches.isEmpty ||
        code.length != 1 ||
        code.codeUnitAt(0) < 65 ||
        code.codeUnitAt(0) >= 65 + matches.first.options.length) {
      return false;
    }
    if (question == 'Q04') {
      final selected = List<String>.from(answers[question] as List? ?? []);
      if (selected.contains(code)) {
        selected.remove(code);
      } else {
        if (selected.length >= 2) return false;
        selected.add(code);
      }
      answers[question] = selected;
    } else {
      answers[question] = code;
    }
    error = null;
    saved = false;
    _notify();
    return true;
  }

  bool get isComplete => questions.every((q) {
    final value = answers[q.code];
    if (q.code == 'Q04') {
      return value is List &&
          value.isNotEmpty &&
          value.length <= 2 &&
          value.toSet().length == value.length;
    }
    return value is String &&
        value.length == 1 &&
        value.codeUnitAt(0) >= 65 &&
        value.codeUnitAt(0) < 65 + q.options.length;
  });
  Future<bool> save({bool confirm = false}) async {
    final current = session;
    final snapshot = profile;
    if (current == null || snapshot == null || busy || conflict) return false;
    if (confirm && !isComplete) {
      error = const ApiFailure(422, 'INVALID_ONBOARDING');
      _notify();
      return false;
    }
    final generation = _generation;
    busy = true;
    error = null;
    saved = false;
    _notify();
    try {
      final result = await repository.save(current, {
        'answers': _copy(answers),
        'onboardingVersion': '0.5',
        'revision': snapshot.revision,
        'timezone': snapshot.timezone,
        'confirm': confirm,
      });
      if (generation != _generation) return false;
      profile = result;
      answers = _copy(result.answers);
      saved = true;
      return true;
    } on ApiFailure catch (e) {
      if (generation == _generation) {
        error = e;
        conflict = e.status == 409;
      }
      return false;
    } finally {
      if (generation == _generation) {
        busy = false;
        _notify();
      }
    }
  }

  Future<bool> restartDraft() async {
    if (busy || conflict || profile == null || profile!.completed) return false;
    answers = {};
    return save();
  }

  @override
  void dispose() {
    _generation++;
    _disposed = true;
    super.dispose();
  }
}
