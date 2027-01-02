import 'package:material_ui/material_ui.dart';

/// Tokens sampled from docs/design/FinZ.html. Shared by all native demo screens.
abstract final class FinzDesign {
  static const ink = Color(0xff38251c);
  static const muted = Color(0xff705f55);
  static const canvas = Color(0xfffffaf0);
  static const orange = Color(0xffff8b12);
  static const green = Color(0xff117346);
  static const assets = 'assets/prototype/';
  static const background = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xfffffbee), Color(0xfffff6ed), Color(0xfffffcf3)],
  );
  static ThemeData theme() => ThemeData(
    useMaterial3: true,
    fontFamily: 'Finz',
    scaffoldBackgroundColor: canvas,
    colorScheme: ColorScheme.fromSeed(seedColor: orange, surface: canvas),
    textTheme: ThemeData().textTheme.apply(
      fontFamily: 'Finz',
      bodyColor: ink,
      displayColor: ink,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.all(12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: Color(0xffebd9c3)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: Color(0xffebd9c3)),
      ),
    ),
  );
}

class FinzArt extends StatelessWidget {
  const FinzArt(this.file, {this.size, this.fit = BoxFit.contain, super.key});
  final String file;
  final double? size;
  final BoxFit fit;
  @override
  Widget build(BuildContext context) => Image.asset(
    '${FinzDesign.assets}$file',
    width: size,
    height: size,
    fit: fit,
    excludeFromSemantics: true,
    gaplessPlayback: true,
  );
}

class FinzCard extends StatelessWidget {
  const FinzCard({
    required this.child,
    this.colors = const [Color(0xfffff3bf), Color(0xffffdf83)],
    this.shadow = const Color(0xffecc25e),
    this.padding = const EdgeInsets.all(16),
    this.radius = 22,
    super.key,
  });
  final Widget child;
  final List<Color> colors;
  final Color shadow;
  final EdgeInsetsGeometry padding;
  final double radius;
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(radius),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: colors,
      ),
      boxShadow: [
        BoxShadow(color: shadow, offset: const Offset(0, 5)),
        const BoxShadow(
          color: Color(0x15773900),
          blurRadius: 14,
          offset: Offset(0, 12),
        ),
      ],
    ),
    child: Padding(padding: padding, child: child),
  );
}

class FinzButton extends StatefulWidget {
  const FinzButton({
    required this.label,
    required this.onPressed,
    this.colors = const [Color(0xffffb42c), Color(0xffff8b12)],
    this.foreground = FinzDesign.ink,
    this.compact = false,
    this.autofocus = false,
    super.key,
  });
  final String label;
  final VoidCallback? onPressed;
  final List<Color> colors;
  final Color foreground;
  final bool compact;
  final bool autofocus;
  @override
  State<FinzButton> createState() => _FinzButtonState();
}

class _FinzButtonState extends State<FinzButton> {
  bool pressed = false;
  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 130),
    transform: Matrix4.translationValues(0, pressed ? 3 : 0, 0),
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: widget.colors,
      ),
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        if (!pressed)
          const BoxShadow(color: Color(0xffdc6600), offset: Offset(0, 4)),
      ],
    ),
    child: TextButton(
      autofocus: widget.autofocus,
      onHover: (_) {},
      onPressed: widget.onPressed,
      onLongPress: null,
      style: TextButton.styleFrom(
        foregroundColor: widget.foreground,
        minimumSize: Size(0, widget.compact ? 42 : 48),
        padding: EdgeInsets.symmetric(
          horizontal: widget.compact ? 10 : 14,
          vertical: 10,
        ),
        textStyle: TextStyle(
          fontFamily: 'Finz',
          fontSize: widget.compact ? 14 : 16,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      statesController: null,
      onFocusChange: (_) {},
      child: Listener(
        onPointerDown: (_) => setState(() => pressed = true),
        onPointerUp: (_) => setState(() => pressed = false),
        onPointerCancel: (_) => setState(() => pressed = false),
        child: Text(widget.label, textAlign: TextAlign.center),
      ),
    ),
  );
}

Future<void> showFinzPanel(
  BuildContext context, {
  required String title,
  required String description,
  String eyebrow = 'XEM TRƯỚC',
  Widget? content,
}) => showDialog<void>(
  context: context,
  barrierColor: const Color(0x6645250e),
  builder: (context) => Dialog(
    backgroundColor: FinzDesign.canvas,
    insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 360),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              eyebrow,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xff9c3400),
                letterSpacing: .6,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 20, height: 1.2),
            ),
            const SizedBox(height: 12),
            Text(
              description,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: FinzDesign.muted,
                fontSize: 15,
                height: 1.6,
              ),
            ),
            if (content != null) ...[const SizedBox(height: 12), content],
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FinzButton(
                label: 'Đóng',
                onPressed: () => Navigator.pop(context),
                colors: const [Color(0xffd45100), Color(0xffb13a00)],
                foreground: Colors.white,
              ),
            ),
          ],
        ),
      ),
    ),
  ),
);

class FinzHeader extends StatelessWidget {
  const FinzHeader({this.energy, super.key});
  final int? energy;
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 49,
    child: Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: const SizedBox(
            width: 46,
            height: 49,
            child: FinzArt('asset_01.webp', fit: BoxFit.cover),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _score(
                  context,
                  energy == null ? '🔥' : '⚡',
                  energy == null ? '3 ngày' : '$energy',
                  energy == null
                      ? 'Chuỗi 3 ngày học'
                      : 'Năng lượng $energy trên 100',
                  energy == null
                      ? '3 ngày liên tiếp'
                      : 'Năng lượng · $energy/100',
                  energy == null
                      ? 'Bạn đã học 3 ngày liền.\nHôm nay bạn đã ôn tập. Quay lại vào ngày mai để duy trì chuỗi nhé!'
                      : 'Dùng trong lượt chơi Chi tiêu. Mỗi lượt bắt đầu với 80 năng lượng.\nGặp bạn −10 · Làm thêm −25\nNghỉ ngơi +10 một lần mỗi ngày.\nQua ngày mới +10, tối đa 100.',
                ),
                const SizedBox(width: 7),
                _score(
                  context,
                  '⭐',
                  '120 XP',
                  '120 điểm kinh nghiệm',
                  '120 XP',
                  'Mỗi bài có 3 mốc thưởng. Mỗi mốc chỉ được nhận một lần.\n+5 XP · Xem hết video và nộp đủ câu trả lời hợp lệ.\n+5 XP · Lần đầu đạt 60% trở lên.\n+5 XP · Lần đầu đạt 80% trở lên.\nTối đa 15 XP mỗi bài.',
                ),
                const SizedBox(width: 7),
                _score(
                  context,
                  '🏅',
                  '2',
                  '2 huy hiệu',
                  '2 huy hiệu',
                  'Mỗi huy hiệu được cấp một lần và không cộng thêm XP.\n🏅 Hoàn thành bài học đầu tiên\n🏅 Hoàn thành 3 bài khác nhau',
                  purple: true,
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
  Widget _score(
    BuildContext context,
    String emoji,
    String label,
    String tooltip,
    String title,
    String description, {
    bool purple = false,
  }) => Tooltip(
    message: tooltip,
    child: FinzCard(
      colors: [
        Colors.white,
        purple
            ? const Color(0xfff1eaff)
            : tooltip.startsWith('Năng lượng')
            ? const Color(0xffdcf8e3)
            : const Color(0xfffff1c6),
      ],
      shadow: purple
          ? const Color(0xffd7c7f3)
          : tooltip.startsWith('Năng lượng')
          ? const Color(0xffa5dfc0)
          : const Color(0xffefd196),
      padding: EdgeInsets.zero,
      radius: 16,
      child: TextButton(
        onPressed: () => showFinzPanel(
          context,
          title: title,
          description: description,
          eyebrow: 'HỌC TẬP · DỮ LIỆU MẪU',
        ),
        style: TextButton.styleFrom(
          minimumSize: const Size(0, 39),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          foregroundColor: purple
              ? const Color(0xff674393)
              : const Color(0xff734111),
          textStyle: const TextStyle(fontFamily: 'Finz', fontSize: 15),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 19)),
            const SizedBox(width: 4),
            if (tooltip.startsWith('Năng lượng')) ...[
              SizedBox(
                width: 40,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(9),
                  child: LinearProgressIndicator(
                    value: (energy ?? 80) / 100,
                    minHeight: 9,
                    color: const Color(0xff16ae6d),
                    backgroundColor: const Color(0xffbadfce),
                  ),
                ),
              ),
              const SizedBox(width: 4),
            ],
            Text(label),
          ],
        ),
      ),
    ),
  );
}
