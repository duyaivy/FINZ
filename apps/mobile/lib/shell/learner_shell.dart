import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../onboarding.dart';
import '../core/session.dart';
import 'home_page.dart';

class LearnerShell extends StatefulWidget {
  const LearnerShell({
    super.key,
    this.session,
    this.repository,
    this.authController,
  });
  final AuthenticatedSession? session;
  final LearningRepository? repository;
  final SessionController? authController;
  @override
  State<LearnerShell> createState() => _LearnerShellState();
}

class _LearnerShellState extends State<LearnerShell> {
  late OnboardingController controller;
  HttpLearningRepository? _ownedApi;
  int step = 0;
  bool editing = false;
  bool connection = false;
  String destination = '';
  Future<void> Function()? retry;
  final origin = TextEditingController();
  final token = TextEditingController();
  String? connectionError;
  @override
  void initState() {
    super.initState();
    _initialize();
  }

  void _initialize() {
    final repository =
        widget.repository ?? (_ownedApi = HttpLearningRepository());
    controller = OnboardingController(repository)..addListener(_changed);
    if (widget.session != null) controller.connect(widget.session!);
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void didUpdateWidget(covariant LearnerShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    final old = oldWidget.session;
    final next = widget.session;
    if (oldWidget.repository != widget.repository) {
      controller.removeListener(_changed);
      controller.dispose();
      _ownedApi?.close();
      _ownedApi = null;
      _resetView();
      _initialize();
    } else if (old?.accountId != next?.accountId ||
        old?.accessToken != next?.accessToken ||
        old?.origin != next?.origin) {
      _resetView();
      if (next == null) {
        controller.logout();
      } else {
        controller.connect(next);
      }
    }
  }

  void _resetView() {
    step = 0;
    editing = false;
    destination = '';
    retry = null;
    connection = false;
  }

  @override
  void dispose() {
    controller.removeListener(_changed);
    controller.dispose();
    _ownedApi?.close();
    origin.dispose();
    token.dispose();
    super.dispose();
  }

  void _logout() {
    controller.logout();
    final auth = widget.authController;
    if (auth != null) unawaited(auth.logout());
    token.clear();
    _resetView();
    setState(() {});
  }

  Future<void> _move(int target, {bool confirm = false}) async {
    retry = () => _move(target, confirm: confirm);
    if (await controller.save(confirm: confirm)) {
      if (!mounted) return;
      setState(() {
        step = target;
        if (confirm && controller.profile!.completed) {
          editing = false;
          destination = '';
        }
        retry = null;
      });
    }
  }

  Widget _error() {
    final error = controller.error;
    if (error == null) return const SizedBox.shrink();
    final message = controller.conflict
        ? 'Hồ sơ đã thay đổi trên phiên khác. Tải bản mới và kiểm tra trước khi chỉnh sửa tiếp.'
        : error.status == 422
        ? 'Vui lòng kiểm tra câu trả lời${error.fields.isEmpty ? '.' : ': ${error.fields.join(', ')}.'}'
        : error.status == 401 || error.status == 403
        ? 'Phiên không còn quyền truy cập. Vui lòng đăng nhập lại.'
        : error.code == 'INVALID_RESPONSE'
        ? 'Chưa thể đọc hồ sơ từ máy chủ. Vui lòng thử lại.'
        : 'Chưa thể đồng bộ. Câu trả lời đang giữ trong phiên này; vui lòng thử lại.';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(message),
            if (controller.conflict)
              TextButton(
                onPressed: controller.busy
                    ? null
                    : () async {
                        retry = null;
                        await controller.reload();
                        if (mounted && controller.error == null) {
                          setState(() {
                            step = 0;
                          });
                        }
                      },
                child: const Text('Tải bản mới'),
              )
            else if (error.status != 401 && error.status != 403)
              TextButton(
                onPressed: controller.busy
                    ? null
                    : () async {
                        if (retry != null) {
                          await retry!();
                        } else {
                          await controller.reload();
                        }
                      },
                child: const Text('Thử lại'),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = controller;
    if (c.profile?.completed == true &&
        !editing &&
        widget.authController != null) {
      return HomePage(
        session: widget.authController!,
        featureFlags: c.profile!.featureFlags,
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: _completed(),
        ),
        onProfile: () => setState(() => destination = 'profile'),
        onSectionSelected: (section) => setState(() => destination = section),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('FinZ'),
        actions: [
          if (c.session != null)
            IconButton(
              tooltip: 'Đăng xuất',
              onPressed: _logout,
              icon: const Icon(Icons.logout),
            ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                if (c.busy) const LinearProgressIndicator(),
                if (c.session == null)
                  ..._entry()
                else ...[
                  _error(),
                  if (c.profile != null)
                    if (!c.profile!.completed || editing)
                      ..._form()
                    else
                      ..._completed(),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _entry() => [
    const Text(
      'Chào mừng đến FinZ',
      style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
    ),
    const SizedBox(height: 12),
    const Text(
      'Đăng nhập bằng tài khoản của bạn để khôi phục hồ sơ và bản nháp đã đồng bộ.',
    ),
    const SizedBox(height: 12),
    const Text('Kết nối đăng nhập đang được hoàn thiện.'),
    if (kDebugMode) ...[
      TextButton(
        onPressed: () => setState(() => connection = !connection),
        child: const Text('Phiên thử nội bộ'),
      ),
      if (connection) ...[
        const Text(
          'Chỉ dùng phiên đã được API cấp để thử nội bộ. Token chỉ giữ trong bộ nhớ, không lưu trên thiết bị.',
        ),
        TextField(
          controller: origin,
          decoration: const InputDecoration(labelText: 'Địa chỉ API'),
          keyboardType: TextInputType.url,
          autocorrect: false,
        ),
        TextField(
          controller: token,
          decoration: const InputDecoration(labelText: 'Access token'),
          obscureText: true,
          enableSuggestions: false,
          autocorrect: false,
        ),
        if (connectionError != null) Text(connectionError!),
        FilledButton(
          onPressed: () async {
            try {
              final session = AuthenticatedSession(
                accountId: 'internal-session',
                origin: Uri.parse(origin.text.trim()),
                accessToken: token.text.trim(),
              );
              token.clear();
              connectionError = null;
              await controller.connect(session);
            } on ArgumentError {
              setState(
                () => connectionError = 'Dùng HTTPS cho API từ xa; HTTP chỉ cho máy phát triển cục bộ.',
              );
            } on FormatException {
              setState(() => connectionError = 'Địa chỉ API không hợp lệ.');
            }
          },
          child: const Text('Kết nối phiên'),
        ),
      ],
    ],
  ];
  List<Widget> _form() {
    final c = controller;
    final q = questions[step];
    final selected = c.answers[q.code];
    final locked = c.busy || c.conflict;
    final hasAnswer = q.code == 'Q04'
        ? selected is List && selected.isNotEmpty
        : selected is String;
    return [
      Text(
        editing ? 'Chỉnh sửa hồ sơ' : 'Làm quen cùng FinZ',
        style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 8),
      const Text(
        'Tôn trọng quyền riêng tư: bạn có thể từ chối chia sẻ độ tuổi và nguồn tiền. Thông tin dùng để chọn bối cảnh học; tự đánh giá không phải điểm kiến thức.',
      ),
      const SizedBox(height: 16),
      Text('Câu ${step + 1}/6 · ${q.code}'),
      Text(
        q.title,
        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
      ),
      const SizedBox(height: 12),
      for (var i = 0; i < q.options.length; i++)
        Builder(
          builder: (context) {
            final code = String.fromCharCode(65 + i);
            final checked = selected is List
                ? selected.contains(code)
                : selected == code;
            return Card(
              child: ListTile(
                key: ValueKey('${q.code}-$code'),
                title: Text('$code. ${q.options[i]}'),
                leading: Icon(
                  checked ? Icons.check_circle : Icons.circle_outlined,
                ),
                trailing: checked && selected is List
                    ? Text('${selected.indexOf(code) + 1}')
                    : null,
                onTap: locked
                    ? null
                    : () {
                        if (!c.choose(q.code, code)) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Chỉ chọn tối đa 2 mục tiêu.'),
                            ),
                          );
                        }
                      },
              ),
            );
          },
        ),
      if (c.saved) const Text('Đã đồng bộ với máy chủ.'),
      const SizedBox(height: 12),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          if (step > 0)
            OutlinedButton(
              onPressed: locked ? null : () => _move(step - 1),
              child: const Text('Quay lại'),
            ),
          OutlinedButton(
            onPressed: locked
                ? null
                : () {
                    retry = () async {
                      await c.save();
                    };
                    c.save();
                  },
            child: const Text('Lưu nháp'),
          ),
          FilledButton(
            onPressed: locked || !hasAnswer || (step == 5 && !c.isComplete)
                ? null
                : () => _move(step == 5 ? 0 : step + 1, confirm: step == 5),
            child: Text(step == 5 ? 'Hoàn tất' : 'Tiếp tục'),
          ),
        ],
      ),
      if (!c.profile!.completed)
        TextButton(
          onPressed: locked
              ? null
              : () async {
                  final dialogSession = c.session;
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Làm lại bản nháp?'),
                      content: const Text(
                        'Các câu trả lời đã lưu sẽ được xóa để bạn trả lời từ đầu.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('Giữ bản nháp'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text('Làm lại'),
                        ),
                      ],
                    ),
                  );
                  if (confirm == true &&
                      mounted &&
                      identical(c, controller) &&
                      identical(dialogSession, c.session)) {
                    retry = () async {
                      if (await c.restartDraft() && mounted) {
                        setState(() => step = 0);
                      }
                    };
                    await retry!();
                  }
                },
          child: const Text('Làm lại bản nháp'),
        ),
      if (editing)
        TextButton(
          onPressed: locked
              ? null
              : () async {
                  await c.reload();
                  if (mounted && c.error == null) {
                    setState(() {
                      editing = false;
                      destination = 'profile';
                    });
                  }
                },
          child: const Text('Hủy chỉnh sửa và tải hồ sơ'),
        ),
    ];
  }

  List<Widget> _completed() {
    final p = controller.profile!;
    final learning = p.featureFlags['learningEnabled'] == true;
    final simulation = p.featureFlags['simulationEnabled'] == true;
    return [
      const Text(
        'Hồ sơ đã hoàn tất',
        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
      ),
      Wrap(
        spacing: 8,
        children: [
          if (learning)
            TextButton(
              onPressed: () => setState(() => destination = 'learning'),
              child: const Text('Học tập'),
            ),
          if (simulation)
            TextButton(
              onPressed: () => setState(() => destination = 'simulation'),
              child: const Text('Tổ Ong'),
            ),
          TextButton(
            onPressed: () => setState(() => destination = 'profile'),
            child: const Text('Hồ sơ'),
          ),
        ],
      ),
      if (simulation &&
          (destination == 'simulation' ||
              (!learning && destination != 'profile'))) ...[
        const Text('Tổ Ong', style: TextStyle(fontSize: 22)),
        const Text(
          'Tính năng đã được bật cho tài khoản. Nội dung mô phỏng sẽ được kết nối khi sẵn sàng.',
        ),
      ] else if (destination == 'review' &&
          p.featureFlags['reviewEnabled'] == true) ...[
        const Text('Ôn tập', style: TextStyle(fontSize: 22)),
        const Text(
          'Thẻ ôn theo nhịp học sẽ được kết nối khi học liệu sẵn sàng.',
        ),
      ] else if (destination == 'profile') ...[
        Text('XP: ${p.xpTotal}'),
        Text('Bài đang học và lịch sử: ${p.lessonProgress.length} bản ghi'),
        Text('Nhịp học: ${p.effectivePace ?? 'Chưa khai báo'}'),
        for (final q in questions) Text('${q.title}\n${_answerLabel(q)}'),
        FilledButton(
          onPressed: () => setState(() {
            editing = true;
            step = 0;
          }),
          child: const Text('Chỉnh sửa hồ sơ'),
        ),
      ] else if (learning) ...[
        const Text('Lộ trình học', style: TextStyle(fontSize: 22)),
        for (final code in p.preferredLessonCodes)
          Card(
            child: ListTile(
              title: Text(code),
              subtitle: const Text('Ưu tiên học tập từ hồ sơ'),
            ),
          ),
        const Text('Nội dung bài học sẽ được kết nối khi học liệu sẵn sàng.'),
      ] else if (!simulation)
        const Text('Chưa có tính năng học nào được bật cho tài khoản.'),
      Text(
        'Kiến thức: ${p.mastery == null ? 'Chưa có dữ liệu' : p.mastery.toString()}',
      ),
    ];
  }

  String _answerLabel(OnboardingQuestion q) {
    final answer = controller.answers[q.code];
    final codes = answer is List ? answer : [if (answer is String) answer];
    return codes
        .map((code) {
          final index = code is String && code.length == 1
              ? code.codeUnitAt(0) - 65
              : -1;
          return index >= 0 && index < q.options.length
              ? '$code. ${q.options[index]}'
              : 'Chưa khai báo';
        })
        .join(' → ');
  }
}
