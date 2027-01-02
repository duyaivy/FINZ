import 'package:material_ui/material_ui.dart';

import '../core/api_client.dart';
import '../core/session.dart';
import '../onboarding.dart';
import 'learner_shell.dart';

/// Reuses the active session for refresh, cancellation and origin isolation.
class SessionLearningRepository implements LearningRepository {
  SessionLearningRepository(this.auth);
  final SessionController auth;

  Future<LearningSnapshot> _request(
    AuthenticatedSession boundary,
    String method,
    String path, [
    Map<String, dynamic>? body,
  ]) async {
    if (!auth.isAuthenticated ||
        auth.user!['id'] != boundary.accountId ||
        auth.api.config.baseUri != boundary.origin) {
      throw const ApiFailure(401, 'SESSION_ENDED');
    }
    try {
      return LearningSnapshot.fromJson(
        await auth.request(method, path, body: body),
      );
    } on ApiException catch (e) {
      throw ApiFailure(e.status ?? 0, e.code, fields: e.fields);
    } on FormatException {
      throw const ApiFailure(0, 'INVALID_RESPONSE');
    } on TypeError {
      throw const ApiFailure(0, 'INVALID_RESPONSE');
    }
  }

  @override
  Future<LearningSnapshot> load(AuthenticatedSession session) =>
      _request(session, 'GET', '/api/v1/me/learning');
  @override
  Future<LearningSnapshot> save(
    AuthenticatedSession session,
    Map<String, dynamic> request,
  ) => _request(session, 'PUT', '/api/v1/me/onboarding', request);
}

class AuthenticatedLearnerHome extends StatefulWidget {
  const AuthenticatedLearnerHome({required this.session, super.key});
  final SessionController session;
  @override
  State<AuthenticatedLearnerHome> createState() =>
      _AuthenticatedLearnerHomeState();
}

class _AuthenticatedLearnerHomeState extends State<AuthenticatedLearnerHome> {
  late final repository = SessionLearningRepository(widget.session);
  // This is an account boundary, never a bearer. The repository gets credentials
  // exclusively from SessionController; rotations do not reconnect the form.
  late final boundary = AuthenticatedSession(
    accountId: widget.session.user!['id'] as String,
    origin: widget.session.api.config.baseUri,
    accessToken: 'managed-by-session-controller',
  );
  @override
  Widget build(BuildContext context) => LearnerShell(
    session: boundary,
    repository: repository,
    authController: widget.session,
  );
}
