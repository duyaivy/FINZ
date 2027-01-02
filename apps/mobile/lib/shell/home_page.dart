import 'package:material_ui/material_ui.dart';

import '../core/api_client.dart';
import '../core/session.dart';
import 'theme.dart';

class HomePage extends StatefulWidget {
  const HomePage({required this.session, super.key});
  final SessionController session;
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  var _index = 0;
  bool _checking = false;
  String? _health;
  static const _modules = [
    ('Học tập', 'Lộ trình bài học và quiz', Icons.school_outlined),
    ('Ôn tập', 'Thẻ ôn theo nhịp học', Icons.style_outlined),
    ('Tổ Ong', 'Tình huống mô phỏng', Icons.hive_outlined),
  ];

  Future<void> _checkHealth() async {
    if (_checking) return;
    setState(() {
      _checking = true;
      _health = null;
    });
    String message;
    try {
      final result = await widget.session.request('GET', '/api/health');
      message = result['status'] == 'UP'
          ? 'API sẵn sàng.'
          : 'API chưa sẵn sàng.';
    } on ApiException catch (e) {
      message = e.message;
    }
    if (mounted) {
      setState(() {
        _checking = false;
        _health = message;
      });
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('FinZ'),
      actions: [
        IconButton(
          onPressed: widget.session.logout,
          tooltip: 'Đăng xuất',
          icon: const Icon(Icons.logout),
        ),
      ],
    ),
    body: ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(
          'Khung ứng dụng người học',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 8),
        Text('Xin chào, ${widget.session.user?['displayName'] ?? ''}'),
        if (widget.session.api.config.mock)
          const Chip(label: Text('Môi trường mock')),
        const SizedBox(height: 24),
        Card(
          child: ListTile(
            leading: Icon(_modules[_index].$3),
            title: Text(_modules[_index].$1),
            subtitle: Text(_modules[_index].$2),
          ),
        ),
        const SizedBox(height: 20),
        const Text('Các tính năng học tập sẽ được nối vào khung này.'),
        const SizedBox(height: 20),
        OutlinedButton.icon(
          key: const Key('health'),
          onPressed: _checking ? null : _checkHealth,
          icon: const Icon(Icons.wifi),
          label: Text(_checking ? 'Đang kiểm tra…' : 'Kiểm tra kết nối API'),
        ),
        if (_health != null) StatusMessage(_health!),
      ],
    ),
    bottomNavigationBar: NavigationBar(
      selectedIndex: _index,
      onDestinationSelected: (value) => setState(() => _index = value),
      destinations: [
        for (final module in _modules)
          NavigationDestination(icon: Icon(module.$3), label: module.$1),
      ],
    ),
  );
}
