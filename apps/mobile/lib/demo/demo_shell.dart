import 'package:material_ui/material_ui.dart';

import '../shell/design_system.dart';
import '../shell/navigation_icon.dart';
import 'demo_repository.dart';
import 'learning_home.dart';
import 'hive/hive_controller.dart';
import 'hive/hive_store.dart';
import 'hive/hive_lobby.dart';
import 'hive/hive_game.dart';
import 'achievements/achievements_screen.dart';
import 'spending/spending_sheet.dart';

class DemoShell extends StatefulWidget {
  const DemoShell({
    this.repository = const MockDemoRepository(),
    this.hiveController,
    super.key,
  });
  final DemoRepository repository;
  final HiveController? hiveController;
  @override
  State<DemoShell> createState() => _DemoShellState();
}

class _DemoShellState extends State<DemoShell> {
  int index = 0;
  int homeRevision = 0;
  late final hiveController =
      widget.hiveController ?? HiveController(store: PreferencesHiveStore());
  @override
  void initState() {
    super.initState();
    if (!hiveController.ready) hiveController.restore();
  }

  @override
  void dispose() {
    if (widget.hiveController == null) hiveController.dispose();
    super.dispose();
  }

  void hive() => setState(() => index = 1);
  void playHive() {
    if (!hiveController.ready) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Theme(
          data: FinzDesign.theme(),
          child: HiveGame(controller: hiveController),
        ),
      ),
    );
  }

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
            child: index == 1
                ? HiveLobby(controller: hiveController, onPlay: playHive)
                : LearningHome(
                    key: ValueKey(homeRevision),
                    repository: widget.repository,
                    onHive: () {
                      hive();
                      playHive();
                    },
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
                    () => showSpendingCheck(
                      context,
                      imageAllowed: widget.repository.transactionImagesAllowed,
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
                if (item.$1 == 'Thành tích') {
                  openAchievements(
                    context,
                    onContinueLearning: () => setState(() {
                      index = 0;
                      homeRevision++;
                    }),
                  );
                  return;
                }
                showFinzPanel(
                  context,
                  title: item.$1,
                  description: item.$1 == 'Hồ sơ của tôi'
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
