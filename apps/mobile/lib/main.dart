import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'core/api_client.dart';
import 'core/config.dart';
import 'core/mock_api.dart';
import 'core/session.dart';
import 'core/token_store.dart';
import 'demo/demo_shell.dart';
import 'shell/design_system.dart';
import 'shell/auth_page.dart';
import 'shell/session_learning.dart';
import 'shell/theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  const demo = bool.fromEnvironment('FINZ_DEMO');
  runApp(const FinzApp(initialRoute: demo ? '/demo' : '/auth'));
}

SessionController createSession(ApiConfig config) {
  if (kIsWeb && !config.mock) {
    throw ArgumentError(
      'Web development supports mock mode only; native secure storage is required.',
    );
  }
  return SessionController(
    api: ApiClient(
      config: config,
      httpClient: config.mock ? MockApiClient() : http.Client(),
    ),
    store: config.mock
        ? MemoryTokenStore()
        : SecureTokenStore(namespace: config.baseUri.toString()),
  );
}

class FinzApp extends StatefulWidget {
  const FinzApp({this.session, this.initialRoute = '/auth', super.key});
  final SessionController? session;
  final String initialRoute;
  @override
  State<FinzApp> createState() => _FinzAppState();
}

class _FinzAppState extends State<FinzApp> {
  SessionController? _session;

  @override
  void initState() {
    super.initState();
    try {
      _session = widget.session ?? createSession(ApiConfig.fromEnvironment());
      unawaited(_session!.restore());
    } on ArgumentError {
      /* Invalid build configuration is shown safely. */
    }
  }

  @override
  void dispose() {
    if (widget.session == null) _session?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'FinZ',
    debugShowCheckedModeBanner: false,
    theme: finzTheme(),
    initialRoute: widget.initialRoute,
    onGenerateInitialRoutes: (name) => [_route(name)],
    onGenerateRoute: (settings) => _route(settings.name ?? '/auth'),
  );

  MaterialPageRoute<void> _route(String name) => MaterialPageRoute(
    settings: RouteSettings(name: name),
    builder: (_) {
      final session = _session;
      if (name == '/demo' && session?.api.config.mock == true) {
        return Theme(data: FinzDesign.theme(), child: const DemoShell());
      }
      if (session == null) {
        return const Scaffold(
          body: Center(
            child: Text(
              'Cấu hình API chưa hợp lệ. Cần API_BASE_URL HTTPS cho bản release.',
            ),
          ),
        );
      }
      // Every route enters the same authoritative session gate, including deep links.
      return AnimatedBuilder(
        animation: session,
        builder: (context, _) {
          if (!session.initialized) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          return session.isAuthenticated
              ? AuthenticatedLearnerHome(
                  key: ValueKey(session.user!['id']),
                  session: session,
                )
              : AuthPage(session: session);
        },
      );
    },
  );
}
