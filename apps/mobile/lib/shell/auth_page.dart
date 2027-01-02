import 'package:material_ui/material_ui.dart';

import '../core/session.dart';
import 'theme.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({required this.session, super.key});
  final SessionController session;
  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  Future<void> _login() async {
    if (!_form.currentState!.validate() || widget.session.busy) return;
    final password = _password.text;
    _password.clear();
    await widget.session.login(_email.text, password);
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('FinZ')),
    body: Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Đăng nhập',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 12),
                Text(
                  widget.session.api.config.mock
                      ? 'Môi trường mock'
                      : 'Tiếp tục hành trình học cùng FinZ.',
                ),
                if (widget.session.api.config.mock)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      'Dữ liệu mẫu, không kết nối máy chủ. Dùng email và mật khẩu giả.',
                    ),
                  ),
                const SizedBox(height: 20),
                TextFormField(
                  key: const Key('email'),
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.username],
                  textInputAction: TextInputAction.next,
                  enabled: !widget.session.busy,
                  maxLength: 254,
                  decoration: const InputDecoration(labelText: 'Email'),
                  validator: (value) =>
                      value == null ||
                          !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
                              .hasMatch(value.trim())
                      ? 'Nhập email hợp lệ.'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const Key('password'),
                  controller: _password,
                  obscureText: true,
                  autocorrect: false,
                  enableSuggestions: false,
                  autofillHints: const [AutofillHints.password],
                  enabled: !widget.session.busy,
                  decoration: const InputDecoration(labelText: 'Mật khẩu'),
                  validator: (value) =>
                      value == null || value.isEmpty ? 'Nhập mật khẩu.' : null,
                  onFieldSubmitted: (_) => _login(),
                ),
                if (widget.session.error != null)
                  StatusMessage(widget.session.error!),
                const SizedBox(height: 20),
                FilledButton(
                  key: const Key('login'),
                  onPressed: widget.session.busy ? null : _login,
                  child: Text(
                    widget.session.busy ? 'Đang đăng nhập…' : 'Đăng nhập',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
