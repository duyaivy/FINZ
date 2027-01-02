import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../shell/design_system.dart';
import 'achievements_repository.dart';

Future<void> openAchievements(
  BuildContext context, {
  AchievementsRepository repository = const MockAchievementsRepository(),
  VoidCallback? onContinueLearning,
}) => Navigator.of(context).push(
  MaterialPageRoute<void>(
    builder: (_) => Theme(
      data: FinzDesign.theme(),
      child: AchievementsScreen(
        repository: repository,
        onContinueLearning: onContinueLearning,
      ),
    ),
  ),
);

/// Native implementation of the #trophy dialog from docs/design/FinZ.html.
class AchievementsScreen extends StatefulWidget {
  const AchievementsScreen({
    this.repository = const MockAchievementsRepository(),
    this.onContinueLearning,
    this.now,
    super.key,
  });

  final AchievementsRepository repository;
  final VoidCallback? onContinueLearning;
  final DateTime? now;

  @override
  State<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends State<AchievementsScreen> {
  static const _ink = Color(0xff442915);
  static const _bodyInk = Color(0xff715640);
  static const _weekdays = ['CN', 'T2', 'T3', 'T4', 'T5', 'T6', 'T7'];

  final _xpKey = GlobalKey();
  final _badgeDetailKey = GlobalKey();
  final _leadersKey = GlobalKey();

  bool _showXp = false;
  int? _selectedBadgeId;
  bool _showLeaders = false;
  int _firstCorrect = 2;
  int _retryCorrect = 4;
  bool _closing = false;

  void _scrollTo(GlobalKey key) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = key.currentContext;
      if (!mounted || ctx == null) return;
      Scrollable.ensureVisible(
        ctx,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 220),
      );
    });
  }

  void _toggleXp() {
    setState(() => _showXp = !_showXp);
    if (_showXp) _scrollTo(_xpKey);
  }

  void _toggleBadge(int id) {
    setState(() => _selectedBadgeId = _selectedBadgeId == id ? null : id);
    if (_selectedBadgeId != null) _scrollTo(_badgeDetailKey);
  }

  void _toggleLeaders() {
    setState(() => _showLeaders = !_showLeaders);
    if (_showLeaders) _scrollTo(_leadersKey);
  }

  void _close({VoidCallback? afterPop}) {
    if (_closing || ModalRoute.of(context)?.isCurrent != true) return;
    _closing = true;
    Navigator.of(context).pop();
    afterPop?.call();
  }

  void _continueLearning() => _close(afterPop: widget.onContinueLearning);

  @override
  Widget build(BuildContext context) {
    final data = widget.repository.load();
    final calc = widget.repository.calculateXp(
      firstCorrect: _firstCorrect,
      retryCorrect: _retryCorrect,
    );
    final selectedBadge = _selectedBadgeId == null
        ? null
        : data.badges.where((b) => b.id == _selectedBadgeId).firstOrNull;
    final today = widget.now ?? DateTime.now();

    return Scaffold(
      backgroundColor: const Color(0xfffff5da),
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xfffff5da), Color(0xfffffaf1)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                children: [
                  _buildHeader(),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final compact = constraints.maxWidth <= 350;
                        return SingleChildScrollView(
                          key: const Key('achievements-scroll'),
                          padding: EdgeInsets.fromLTRB(
                            compact ? 10 : 16,
                            6,
                            compact ? 10 : 16,
                            22,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _buildHero(data.xp),
                              if (_showXp) _buildXpCard(calc),
                              _buildStreakCard(
                                data.streakDays,
                                today,
                                compact: compact,
                              ),
                              _buildBadgesCard(
                                data.badges,
                                selectedBadge,
                                compact: compact,
                              ),
                              _buildLeaderboardCard(data, compact: compact),
                              _buildContinueButton(),
                              const SizedBox(height: 12),
                              const Text(
                                'Dữ liệu minh họa',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: 'Finz',
                                  fontSize: 12,
                                  color: Color(0xff83684e),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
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

  Widget _buildHeader() => Container(
    color: const Color(0xfffff5da),
    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
    child: Row(
      children: [
        Semantics(
          button: true,
          label: 'Quay lại',
          excludeSemantics: true,
          child: Tooltip(
            message: 'Quay lại',
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: _close,
              child: SizedBox(
                width: 48,
                height: 48,
                child: Center(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: const Color(0xfffffdf8),
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0xfff1d6a9),
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    child: const SizedBox(
                      width: 38,
                      height: 38,
                      child: Center(
                        child: Text(
                          '‹',
                          style: TextStyle(
                            fontFamily: 'FinzRegular',
                            fontSize: 28,
                            height: 1,
                            color: _ink,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const Expanded(
          child: Text(
            'Thành tích',
            textAlign: TextAlign.center,
            style: TextStyle(fontFamily: 'Finz', fontSize: 20, color: _ink),
          ),
        ),
        const SizedBox(width: 48),
      ],
    ),
  );

  Widget _buildHero(int xp) => Padding(
    padding: const EdgeInsets.only(bottom: 19),
    child: LayoutBuilder(
      builder: (context, constraints) => Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 17),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(26),
              gradient: const LinearGradient(
                begin: Alignment(-0.88, -0.46),
                end: Alignment(0.88, 0.46),
                stops: [0.0, 0.76, 1.0],
                colors: [
                  Color(0xffff921c),
                  Color(0xffffcd51),
                  Color(0xffffdb79),
                ],
              ),
              boxShadow: const [
                BoxShadow(color: Color(0xffea8017), offset: Offset(0, 5)),
              ],
            ),
            child: Padding(
              padding: EdgeInsets.only(right: constraints.maxWidth * 0.32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Điểm kinh nghiệm',
                    style: TextStyle(
                      fontFamily: 'Finz',
                      fontSize: 14,
                      color: _ink,
                    ),
                  ),
                  Text(
                    '$xp XP',
                    style: const TextStyle(
                      fontFamily: 'Finz',
                      fontSize: 39,
                      height: 1.2,
                      letterSpacing: -1,
                      color: _ink,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Semantics(
                    button: true,
                    expanded: _showXp,
                    child: InkWell(
                      key: const Key('achievements-how-xp'),
                      borderRadius: BorderRadius.circular(14),
                      onTap: _toggleXp,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 48),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          widthFactor: 1,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: const Color(0xfffff8df),
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0xffdc7619),
                                  offset: Offset(0, 3),
                                ),
                              ],
                            ),
                            child: const Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 7,
                              ),
                              child: Text(
                                'Cách nhận XP　›',
                                style: TextStyle(
                                  fontFamily: 'Finz',
                                  fontSize: 13,
                                  color: _ink,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: -8,
            right: 0,
            bottom: -8,
            width: constraints.maxWidth * 0.42,
            child: const IgnorePointer(
              child: FinzArt('asset_07.png', fit: BoxFit.contain),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _whiteCard({required Widget child, Key? key}) => Container(
    key: key,
    margin: const EdgeInsets.only(bottom: 15),
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      boxShadow: const [
        BoxShadow(color: Color(0xffeedfc6), offset: Offset(0, 4)),
      ],
    ),
    child: child,
  );

  Widget _pill(String text) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: BoxDecoration(
      color: const Color(0xfffff0cb),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Text(
      text,
      style: const TextStyle(
        fontFamily: 'Finz',
        fontSize: 13,
        color: Color(0xff9b4200),
      ),
    ),
  );

  Widget _cardHeader(String title, String? pillText, {bool compact = false}) =>
      Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 7,
        runSpacing: 6,
        children: [
          Text(
            title,
            style: TextStyle(
              fontFamily: 'Finz',
              fontSize: compact ? 15 : 17,
              color: _ink,
            ),
          ),
          if (pillText != null) _pill(pillText),
        ],
      );

  Widget _infoBox({required Widget child, Key? key}) => Container(
    key: key,
    margin: const EdgeInsets.only(top: 12),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: const Color(0xfffff8e8),
      borderRadius: BorderRadius.circular(14),
    ),
    child: child,
  );

  Widget _valueRow(String label, String value) => Container(
    padding: const EdgeInsets.symmetric(vertical: 9),
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: Color(0xfff4e4c6))),
    ),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontFamily: 'Finz',
              fontSize: 14,
              color: _ink,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          value,
          style: const TextStyle(
            fontFamily: 'Finz',
            fontSize: 14,
            color: Color(0xffa54b00),
          ),
        ),
      ],
    ),
  );

  Widget _buildXpCard(XpCalculation calc) => _whiteCard(
    key: _xpKey,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _cardHeader('Mỗi bài tối đa 15 XP', null),
        _valueRow('Hoàn thành lần đầu', '+5 XP'),
        _valueRow('Lần đầu đúng từ 60%', '+5 XP'),
        _valueRow('Lần đầu đúng từ 80%', '+5 XP'),
        const SizedBox(height: 9),
        const Text(
          'Xem hết video và nộp đủ câu trả lời hợp lệ để hoàn thành bài, kể cả khi chưa có câu đúng. Mỗi mốc chỉ tính một lần cho mỗi bài. Chơi Tổ Ong không cộng XP.',
          style: TextStyle(
            fontFamily: 'FinzRegular',
            fontSize: 14,
            height: 1.42,
            color: _bodyInk,
          ),
        ),
        _infoBox(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Thử tính điểm một bài',
                style: TextStyle(fontFamily: 'Finz', fontSize: 15, color: _ink),
              ),
              const SizedBox(height: 8),
              _buildSlider(
                sliderKey: const Key('achievements-first-slider'),
                label: 'Lần đầu đúng',
                value: _firstCorrect,
                onChanged: (v) => setState(() => _firstCorrect = v),
              ),
              _buildSlider(
                sliderKey: const Key('achievements-retry-slider'),
                label: 'Làm lại đúng',
                value: _retryCorrect,
                onChanged: (v) => setState(() => _retryCorrect = v),
              ),
              const SizedBox(height: 4),
              Text(
                calc.summary,
                style: const TextStyle(
                  fontFamily: 'Finz',
                  fontSize: 15,
                  color: Color(0xff117352),
                ),
              ),
              const SizedBox(height: 9),
              const Text(
                'Ví dụ này không thay đổi XP của bạn.',
                style: TextStyle(
                  fontFamily: 'FinzRegular',
                  fontSize: 14,
                  height: 1.42,
                  color: _bodyInk,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _buildSlider({
    required Key sliderKey,
    required String label,
    required int value,
    required ValueChanged<int> onChanged,
  }) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 6,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontFamily: 'Finz',
                fontSize: 14,
                color: _ink,
              ),
            ),
            Text(
              '$value/5',
              style: const TextStyle(
                fontFamily: 'Finz',
                fontSize: 14,
                color: _ink,
              ),
            ),
          ],
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: const Color(0xffe87507),
            thumbColor: const Color(0xffe87507),
            overlayColor: const Color(0x26e87507),
            inactiveTrackColor: const Color(0xffecdcc0),
          ),
          child: Semantics(
            label: '$label $value trên 5',
            child: Slider(
              key: sliderKey,
              value: value.toDouble(),
              min: 0,
              max: 5,
              divisions: 5,
              onChanged: (v) => onChanged(v.round()),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _buildStreakCard(
    int streakDays,
    DateTime today, {
    required bool compact,
  }) => _whiteCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _cardHeader(
          '🔥 Chuỗi ngày học',
          '$streakDays ngày liên tiếp',
          compact: compact,
        ),
        const SizedBox(height: 14),
        Row(
          children: List.generate(7, (i) {
            final day = DateTime(today.year, today.month, today.day + i - 4);
            final label = i == 4 ? 'Nay' : _weekdays[day.weekday % 7];
            final lit = i >= 2 && i <= 4;
            final isToday = i == 4;
            final semanticsDate = '${day.day}/${day.month}/${day.year}';
            return Expanded(
              child: Semantics(
                label: lit ? '$semanticsDate đã học' : semanticsDate,
                excludeSemantics: true,
                child: Column(
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        fontFamily: 'Finz',
                        fontSize: 12,
                        color: isToday
                            ? const Color(0xffaf4000)
                            : const Color(0xff816649),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Container(
                      width: compact ? 29 : 34,
                      height: compact ? 29 : 34,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: lit ? null : const Color(0xfff6f2e9),
                        gradient: lit
                            ? const LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [Color(0xffffb62d), Color(0xffff8012)],
                              )
                            : null,
                        boxShadow: lit
                            ? const [
                                BoxShadow(
                                  color: Color(0xffe46509),
                                  offset: Offset(0, 3),
                                ),
                              ]
                            : null,
                      ),
                      child: Text(
                        lit ? '✓' : '${day.day}',
                        style: TextStyle(
                          fontFamily: 'Finz',
                          fontSize: 15,
                          color: lit ? Colors.white : const Color(0xff9a856f),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 9),
        const Text(
          'Hôm nay bạn đã ôn tập. Mai quay lại học cùng FinZ để nối dài chuỗi nhé!',
          style: TextStyle(
            fontFamily: 'FinzRegular',
            fontSize: 14,
            height: 1.42,
            color: _bodyInk,
          ),
        ),
      ],
    ),
  );

  Widget _buildBadgesCard(
    List<AchievementBadge> badges,
    AchievementBadge? selected, {
    required bool compact,
  }) => _whiteCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _cardHeader(
          'Huy hiệu của bạn',
          '${badges.length} / ${badges.length}',
          compact: compact,
        ),
        const SizedBox(height: 13),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < badges.length; i++) ...[
              if (i > 0) const SizedBox(width: 10),
              Expanded(
                child: _buildBadgeTile(
                  badges[i],
                  expanded: _selectedBadgeId == badges[i].id,
                  compact: compact,
                ),
              ),
            ],
          ],
        ),
        if (selected != null)
          _infoBox(
            key: _badgeDetailKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '✓ Đã nhận',
                  style: TextStyle(
                    fontFamily: 'Finz',
                    fontSize: 15,
                    color: _ink,
                  ),
                ),
                const SizedBox(height: 9),
                Text(
                  selected.detail,
                  style: const TextStyle(
                    fontFamily: 'FinzRegular',
                    fontSize: 14,
                    height: 1.42,
                    color: _bodyInk,
                  ),
                ),
              ],
            ),
          ),
      ],
    ),
  );

  Widget _buildBadgeTile(
    AchievementBadge badge, {
    required bool expanded,
    required bool compact,
  }) => Semantics(
    button: true,
    expanded: expanded,
    child: DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: badge.purple
              ? const [Color(0xfff1ebff), Color(0xffe8defc)]
              : const [Color(0xfffff7df), Color(0xffffefc3)],
        ),
        boxShadow: [
          BoxShadow(
            color: badge.purple
                ? const Color(0xffd2baf3)
                : const Color(0xfff2d18b),
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: InkWell(
        key: Key('achievements-badge-${badge.id}'),
        borderRadius: BorderRadius.circular(18),
        onTap: () => _toggleBadge(badge.id),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(6, 11, 6, 10),
          child: Column(
            children: [
              Transform.rotate(
                angle: (badge.purple ? 7 : -7) * math.pi / 180,
                child: Container(
                  width: 54,
                  height: 54,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      begin: Alignment(-0.7, -0.7),
                      end: Alignment(0.7, 0.7),
                      colors: [Color(0xfffffcab), Color(0xffffae15)],
                    ),
                    border: Border.all(
                      width: 4,
                      color: badge.purple
                          ? const Color(0xffb08af3)
                          : const Color(0xffffc832),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: badge.purple
                            ? const Color(0xff895bc9)
                            : const Color(0xffd98217),
                        offset: const Offset(0, 4),
                      ),
                      BoxShadow(
                        color: badge.purple
                            ? const Color(0x26663377)
                            : const Color(0x20994700),
                        blurRadius: 8,
                        offset: const Offset(0, 7),
                      ),
                    ],
                  ),
                  child: Container(
                    width: double.infinity,
                    height: double.infinity,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        width: 2,
                        color: const Color(0xfffff8bc),
                      ),
                    ),
                    child: Text(
                      badge.medalLabel,
                      style: const TextStyle(
                        fontFamily: 'Finz',
                        fontSize: 26,
                        height: 1,
                        color: Color(0xff974210),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                badge.title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Finz',
                  fontSize: compact ? 13 : 15,
                  color: _ink,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                badge.subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'FinzRegular',
                  fontSize: 12,
                  color: _ink,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _buildLeaderboardCard(
    AchievementsData data, {
    required bool compact,
  }) => _whiteCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          button: true,
          expanded: _showLeaders,
          child: InkWell(
            key: const Key('achievements-rank-toggle'),
            borderRadius: BorderRadius.circular(12),
            onTap: _toggleLeaders,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '🏆 Xếp hạng tuần',
                      style: TextStyle(
                        fontFamily: 'Finz',
                        fontSize: compact ? 15 : 16,
                        color: _ink,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  _pill('Hạng ${data.rank}　›'),
                ],
              ),
            ),
          ),
        ),
        if (_showLeaders)
          Column(
            key: _leadersKey,
            children: [
              const SizedBox(height: 6),
              for (final entry in data.leaderboard)
                _valueRow('${entry.rank}　${entry.name}', '${entry.xp} XP'),
            ],
          ),
      ],
    ),
  );

  Widget _buildContinueButton() => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(17),
      gradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xffffaf31), Color(0xffff8415)],
      ),
      boxShadow: const [
        BoxShadow(color: Color(0xffdb6407), offset: Offset(0, 4)),
      ],
    ),
    child: TextButton(
      key: const Key('achievements-continue'),
      onPressed: _continueLearning,
      style: TextButton.styleFrom(
        foregroundColor: _ink,
        padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 16),
        minimumSize: const Size(double.infinity, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17)),
        textStyle: const TextStyle(fontFamily: 'Finz', fontSize: 17),
      ),
      child: const Text('Tiếp tục học　→'),
    ),
  );
}
