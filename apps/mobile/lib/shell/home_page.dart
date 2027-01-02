import 'package:material_ui/material_ui.dart';

import '../core/api_client.dart';
import '../core/session.dart';
import 'theme.dart';

class HomePage extends StatefulWidget {
  const HomePage({
    required this.session,
    this.content,
    this.featureFlags,
    this.onProfile,
    this.onSectionSelected,
    super.key,
  });
  final SessionController session;
  final Widget? content;
  final Map<String, dynamic>? featureFlags;
  final VoidCallback? onProfile;
  final ValueChanged<String>? onSectionSelected;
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
  Widget build(BuildContext context) {
    final flags = widget.featureFlags;
    final modules = [
      if (flags == null || flags['learningEnabled'] == true) _modules[0],
      if (flags == null || flags['reviewEnabled'] == true) _modules[1],
      if (flags == null || flags['simulationEnabled'] == true) _modules[2],
    ];
    final index = _index < modules.length ? _index : 0;
    return Scaffold(
      appBar: AppBar(
        title: const Text('FinZ'),
        actions: [
          if (widget.onProfile != null)
            IconButton(
              onPressed: widget.onProfile,
              tooltip: 'Hồ sơ',
              icon: const Icon(Icons.person_outline),
            ),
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
          if (modules.isNotEmpty)
            Card(
              child: ListTile(
                leading: Icon(modules[index].$3),
                title: Text(modules[index].$1),
                subtitle: Text(modules[index].$2),
              ),
            ),
          const SizedBox(height: 20),
          if (widget.content != null)
            widget.content!
          else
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
      bottomNavigationBar: modules.length < 2
          ? null
          : NavigationBar(
              selectedIndex: index,
              onDestinationSelected: (value) {
                setState(() => _index = value);
                widget.onSectionSelected?.call(switch (modules[value].$1) {
                  'Tổ Ong' => 'simulation',
                  'Ôn tập' => 'review',
                  _ => 'learning',
                });
              },
              destinations: [
                for (final module in modules)
                  NavigationDestination(
                    icon: Icon(module.$3),
                    label: module.$1,
                  ),
              ],
            ),
    );
  }
}
