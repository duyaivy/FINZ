import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'api_client.dart';

class TokenPair {
  const TokenPair(this.accessToken, this.refreshToken, this.expiresIn);

  factory TokenPair.fromJson(Map<String, dynamic> json) {
    final access = json['accessToken'];
    final refresh = json['refreshToken'];
    final expires = json['expiresIn'];
    if (access is! String ||
        access.isEmpty ||
        refresh is! String ||
        refresh.isEmpty ||
        json['tokenType'] != 'Bearer' ||
        expires is! int ||
        expires <= 0) {
      throw const ApiException('INVALID_RESPONSE');
    }
    return TokenPair(access, refresh, expires);
  }

  final String accessToken;
  final String refreshToken;
  final int expiresIn;
  Map<String, dynamic> toJson() => {
    'accessToken': accessToken,
    'refreshToken': refreshToken,
    'tokenType': 'Bearer',
    'expiresIn': expiresIn,
  };

  @override
  String toString() => 'TokenPair[redacted]';
}

abstract interface class TokenStore {
  Future<TokenPair?> read();
  Future<void> write(TokenPair value);
  Future<void> clear();
}

class SecureTokenStore implements TokenStore {
  SecureTokenStore({required String namespace, FlutterSecureStorage? storage})
    : _key = 'finz.session.$namespace',
      _storage = storage ?? const FlutterSecureStorage();

  final String _key;
  final FlutterSecureStorage _storage;

  @override
  Future<TokenPair?> read() async {
    final raw = await _storage.read(key: _key);
    if (raw == null) return null;
    try {
      return TokenPair.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      await clear();
      return null;
    }
  }

  @override
  Future<void> write(TokenPair value) =>
      _storage.write(key: _key, value: jsonEncode(value.toJson()));

  @override
  Future<void> clear() => _storage.delete(key: _key);
}

/// Used by explicit mock mode and injected tests only; no device persistence.
class MemoryTokenStore implements TokenStore {
  TokenPair? value;
  @override
  Future<TokenPair?> read() async => value;
  @override
  Future<void> write(TokenPair value) async {
    this.value = value;
  }

  @override
  Future<void> clear() async {
    value = null;
  }
}
