import 'package:flutter/foundation.dart';

class ApiConfig {
  ApiConfig({
    required String baseUrl,
    this.mock = false,
    this.timeout = const Duration(seconds: 10),
    bool release = false,
  }) : baseUri = Uri.parse(baseUrl) {
    const localHosts = {'localhost', '127.0.0.1', '::1', '10.0.2.2'};
    if (!baseUri.hasAuthority ||
        baseUri.userInfo.isNotEmpty ||
        baseUri.hasQuery ||
        baseUri.hasFragment ||
        (baseUri.path.isNotEmpty && baseUri.path != '/') ||
        (baseUri.scheme != 'https' &&
            !(baseUri.scheme == 'http' &&
                !release &&
                localHosts.contains(baseUri.host))) ||
        timeout <= Duration.zero ||
        (release && mock)) {
      throw ArgumentError('API configuration requires a trusted HTTPS origin.');
    }
  }

  factory ApiConfig.fromEnvironment() {
    const mode = String.fromEnvironment('API_MODE', defaultValue: 'dev');
    if (mode != 'dev' && mode != 'mock') {
      throw ArgumentError('API_MODE must be dev or mock.');
    }
    return ApiConfig(
      baseUrl: const String.fromEnvironment(
        'API_BASE_URL',
        defaultValue: kReleaseMode ? '' : 'http://10.0.2.2:8080',
      ),
      mock: mode == 'mock',
      release: kReleaseMode,
    );
  }

  final Uri baseUri;
  final bool mock;
  final Duration timeout;
}
