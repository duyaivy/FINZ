import 'package:flutter/foundation.dart';

import 'api_client.dart';
import 'token_store.dart';

class SessionController extends ChangeNotifier {
  SessionController({required this.api, required this.store});
  final ApiClient api;
  final TokenStore store;
  TokenPair? _tokens;
  Map<String, dynamic>? user;
  bool busy = false;
  bool initialized = false;
  String? error;
  int _epoch = 0;
  bool _disposed = false;
  Future<TokenPair>? _refreshing;
  int? _refreshEpoch;
  Future<void> _storageQueue = Future.value();

  bool get isAuthenticated => _tokens != null && user != null;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  Future<void> _persist(Future<void> Function() operation) {
    final next = _storageQueue.then((_) => operation());
    _storageQueue = next.catchError((Object _) {});
    return next;
  }

  Future<bool> _clear() async {
    _epoch++;
    _tokens = null;
    user = null;
    _notify();
    try {
      await _persist(store.clear);
      return true;
    } catch (_) {
      error = 'Không thể xóa phiên bảo mật. Vui lòng xóa dữ liệu ứng dụng trên thiết bị.';
      _notify();
      return false;
    }
  }

  Future<void> restore() async {
    final epoch = _epoch;
    busy = true;
    _notify();
    try {
      final stored = await store.read();
      if (epoch != _epoch) return;
      _tokens = stored;
      if (stored != null) {
        final profile = await request('GET', '/api/auth/me');
        if (epoch == _epoch) user = _profile(profile);
      }
    } catch (e) {
      if (epoch == _epoch) {
        error = e is ApiException
            ? e.message
            : 'Không thể đọc phiên bảo mật. Vui lòng đăng nhập lại.';
        await _clear();
      }
    } finally {
      initialized = true;
      busy = false;
      _notify();
    }
  }

  Map<String, dynamic> _profile(Map<String, dynamic> profile) {
    if (profile['id'] is! String ||
        profile['displayName'] is! String ||
        !{'user', 'admin'}.contains(profile['role'])) {
      throw const ApiException('INVALID_RESPONSE');
    }
    return Map.unmodifiable(profile);
  }

  Future<void> login(String email, String password) async {
    if (busy) return;
    busy = true;
    error = null;
    _notify();
    final epoch = _epoch + 1;
    TokenPair? issued;
    try {
      if (!await _clear()) return;
      final tokens = TokenPair.fromJson(
        await api.request(
          'POST',
          '/api/auth/login',
          body: {'email': email.trim(), 'password': password},
        ),
      );
      issued = tokens;
      if (epoch != _epoch) {
        await _revoke(tokens, reportFailure: false);
        return;
      }
      _tokens = tokens;
      final profile = _profile(await request('GET', '/api/auth/me'));
      if (epoch != _epoch) return;
      final currentTokens = _tokens!;
      await _persist(() => store.write(currentTokens));
      if (epoch == _epoch) user = profile;
    } catch (e) {
      if (epoch == _epoch) {
        error = e is ApiException
            ? e.message
            : 'Không thể lưu phiên bảo mật. Vui lòng thử lại.';
        await _clear();
      }
      if (issued != null) await _revoke(issued, reportFailure: false);
    } finally {
      busy = false;
      initialized = true;
      _notify();
    }
  }

  Future<Map<String, dynamic>> request(
    String method,
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final epoch = _epoch;
    final tokens = _tokens;
    if (tokens == null) throw const ApiException('SESSION_ENDED');
    try {
      final data = await api.request(
        method,
        path,
        body: body,
        accessToken: tokens.accessToken,
      );
      if (epoch != _epoch) throw const ApiException('SESSION_ENDED');
      return data;
    } on ApiException catch (e) {
      if (epoch != _epoch || e.status != 401) rethrow;
      // A delayed 401 may refer to a token another request already replaced.
      final current = _tokens;
      if (current == null) throw const ApiException('SESSION_ENDED');
      final replacement = current.accessToken != tokens.accessToken
          ? current
          : await refresh();
      if (epoch != _epoch) throw const ApiException('SESSION_ENDED');
      try {
        final data = await api.request(
          method,
          path,
          body: body,
          accessToken: replacement.accessToken,
        );
        if (epoch != _epoch) throw const ApiException('SESSION_ENDED');
        return data;
      } on ApiException catch (retryError) {
        if (retryError.status == 401 && epoch == _epoch) await _clear();
        rethrow;
      }
    }
  }

  Future<TokenPair> refresh() {
    final pending = _refreshing;
    if (pending != null && _refreshEpoch == _epoch) return pending;
    final epoch = _epoch;
    final tokens = _tokens;
    if (tokens == null) {
      return Future.error(const ApiException('SESSION_ENDED'));
    }
    final task = _rotate(tokens, epoch);
    _refreshing = task;
    _refreshEpoch = epoch;
    return task;
  }

  Future<TokenPair> _rotate(TokenPair tokens, int epoch) async {
    TokenPair? issued;
    try {
      final replacement = TokenPair.fromJson(
        await api.request(
          'POST',
          '/api/auth/refresh',
          body: {'refreshToken': tokens.refreshToken},
        ),
      );
      issued = replacement;
      if (epoch != _epoch) throw const ApiException('SESSION_ENDED');
      await _persist(() => store.write(replacement));
      if (epoch != _epoch) throw const ApiException('SESSION_ENDED');
      _tokens = replacement;
      return replacement;
    } catch (e) {
      if (epoch == _epoch) {
        error = e is ApiException
            ? e.message
            : 'Không thể lưu phiên bảo mật. Vui lòng đăng nhập lại.';
        await _clear();
      }
      // Native writes/deletes can fail after persisting bytes. Revoke the
      // family so a later restore cannot authenticate with those leftovers.
      // Logout also accepts a pre-rotation token after an uncertain response.
      await _revoke(issued ?? tokens, reportFailure: false);
      if (e is ApiException) rethrow;
      throw const ApiException('SESSION_ENDED');
    } finally {
      if (_refreshEpoch == epoch) {
        _refreshing = null;
        _refreshEpoch = null;
      }
    }
  }

  Future<void> _revoke(TokenPair tokens, {bool reportFailure = true}) async {
    try {
      await api.request(
        'POST',
        '/api/auth/logout',
        body: {'refreshToken': tokens.refreshToken},
      );
    } on ApiException {
      if (reportFailure) {
        error ??= 'Đã thoát trên thiết bị. Chưa thể xác nhận thu hồi phiên trên máy chủ.';
      }
    }
  }

  Future<void> logout() async {
    final tokens = _tokens;
    error = null;
    await _clear();
    if (tokens != null) await _revoke(tokens);
    _notify();
  }

  @override
  void dispose() {
    _disposed = true;
    _epoch++;
    api.close();
    super.dispose();
  }
}
