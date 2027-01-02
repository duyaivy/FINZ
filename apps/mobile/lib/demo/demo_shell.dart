import 'package:material_ui/material_ui.dart';

import '../shell/design_system.dart';
import '../shell/navigation_icon.dart';
import 'demo_repository.dart';
import 'learning_home.dart';

class DemoShell extends StatefulWidget {
  const DemoShell({this.repository = const MockDemoRepository(), super.key});
  final DemoRepository repository;
  @override
  State<DemoShell> createState() => _DemoShellState();
}

class _DemoShellState extends State<DemoShell> {
  int index = 0;
  int homeRevision = 0;
  void hive() => showFinzPanel(
    context,
    title: 'Tổ Ong · Ngày 2/7',
    description: 'Ghé cửa hàng mua thực phẩm. Kiểm tra túi chi tiêu và nhớ mục tiêu để dành 150.000 ₫ cuối tuần.',
  );
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: FinzDesign.canvas,
    body: SafeArea(
      bottom: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: DecoratedBox(
            decoration: const BoxDecoration(gradient: FinzDesign.background),
            child: LearningHome(
              key: ValueKey(homeRevision),
              repository: widget.repository,
              onHive: hive,
            ),
          ),
        ),
      ),
    ),
    bottomNavigationBar: Center(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: DecoratedBox(
          decoration: const BoxDecoration(
            color: Color(0xfffffdf8),
            boxShadow: [
              BoxShadow(
                color: Color(0x10763808),
                blurRadius: 20,
                offset: Offset(0, -5),
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(4, 9, 4, 10),
              child: Row(
                children: [
                  _nav(
                    0,
                    'Trang chủ',
                    Icons.home_outlined,
                    () => setState(() {
                      index = 0;
                      homeRevision++;
                    }),
                  ),
                  _nav(1, 'Tổ Ong', Icons.hive_outlined, hive),
                  _nav(
                    2,
                    'Kiểm tra chi tiêu',
                    Icons.document_scanner_outlined,
                    () => showFinzPanel(
                      context,
                      title: 'Kiểm tra chi tiêu',
                      description: 'Bản thử nghiệm dùng giá bạn xác nhận, chưa tự đọc giá từ link.',
                    ),
                  ),
                  _nav(
                    3,
                    'Cộng đồng',
                    Icons.forum_outlined,
                    () => showFinzPanel(
                      context,
                      title: 'Cộng đồng',
                      description: 'Bạn đã ôn tập hôm nay.',
                    ),
                  ),
                  _nav(4, 'Thêm', Icons.more_horiz, more),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
  Widget _nav(int i, String title, IconData icon, VoidCallback onTap) =>
      Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 1),
          child: Semantics(
            selected: index == i,
            child: IconButton(
              tooltip: title,
              onPressed: onTap,
              style: IconButton.styleFrom(
                backgroundColor: index == i
                    ? const Color(0xfffff1bd)
                    : Colors.transparent,
                foregroundColor: index == i
                    ? const Color(0xffa83900)
                    : const Color(0xff715946),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                minimumSize: const Size(0, 48),
              ),
              icon: FinzNavigationIcon(i),
            ),
          ),
        ),
      );
  void more() => showModalBottomSheet<void>(
    context: context,
    backgroundColor: FinzDesign.canvas,
    builder: (c) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final item in [
            ('Thành tích', Icons.emoji_events_outlined),
            ('Hồ sơ của tôi', Icons.person_outline),
            ('Gói nâng cấp', Icons.workspace_premium_outlined),
          ])
            ListTile(
              leading: Icon(item.$2),
              title: Text(item.$1),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.pop(c);
                showFinzPanel(
                  context,
                  title: item.$1,
                  description: item.$1 == 'Thành tích'
                      ? '3 ngày học liên tiếp · 120 XP'
                      : item.$1 == 'Hồ sơ của tôi'
                      ? 'Hồ sơ · Dung'
                      : 'Bản mẫu chưa có bảng giá hay chức năng thanh toán.',
                );
              },
            ),
        ],
      ),
    ),
  );
}
