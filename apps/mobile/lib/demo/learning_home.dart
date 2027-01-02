import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../shell/design_system.dart';
import 'demo_repository.dart';

class LearningHome extends StatefulWidget {
  const LearningHome({
    required this.repository,
    required this.onHive,
    super.key,
  });
  final DemoRepository repository;
  final VoidCallback onHive;
  @override
  State<LearningHome> createState() => _LearningHomeState();
}

class _LearningHomeState extends State<LearningHome> {
  final rootKey = GlobalKey();
  final nodeKeys = List.generate(3, (_) => GlobalKey());
  final scroll = ScrollController();
  final nodeFocus = List.generate(3, (_) => FocusNode());
  int? selected;
  @override
  void initState() {
    super.initState();
    scroll.addListener(close);
  }

  void close({bool restoreFocus = false}) {
    final previous = selected;
    if (previous != null && mounted) {
      setState(() => selected = null);
      if (restoreFocus) nodeFocus[previous].requestFocus();
    }
  }

  @override
  void dispose() {
    scroll.dispose();
    for (final focus in nodeFocus) {
      focus.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: selected == null,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) close(restoreFocus: true);
    },
    child: CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): () =>
            close(restoreFocus: true),
      },
      child: Focus(
        autofocus: true,
        child: LayoutBuilder(
          builder: (context, constraints) => Stack(
            key: rootKey,
            clipBehavior: Clip.none,
            children: [
              SingleChildScrollView(
                key: const Key('learning-scroll'),
                controller: scroll,
                padding: const EdgeInsets.fromLTRB(14, 18, 14, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const FinzHeader(),
                    SizedBox(
                      height: math.max(
                        110,
                        MediaQuery.textScalerOf(context).scale(110),
                      ),
                      child: Stack(
                        alignment: Alignment.centerLeft,
                        children: [
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Chào ${widget.repository.displayName}!',
                                style: const TextStyle(
                                  fontSize: 25,
                                  height: 1.25,
                                ),
                              ),
                              const SizedBox(height: 3),
                              const Text(
                                'Hôm nay mình học tiếp nhé.',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: FinzDesign.muted,
                                ),
                              ),
                            ],
                          ),
                          const Align(
                            alignment: Alignment.centerRight,
                            child: FinzArt('asset_03.png', size: 112),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 9),
                    const FinzCard(
                      colors: [Color(0xffff9721), Color(0xffff7100)],
                      shadow: Color(0xffd35400),
                      padding: EdgeInsets.symmetric(
                        horizontal: 17,
                        vertical: 17,
                      ),
                      radius: 20,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'CHI TIÊU　/　CHỦ ĐỀ 01',
                            style: TextStyle(fontSize: 13, color: Colors.white),
                          ),
                          Text(
                            'Lập kế hoạch tài chính cá nhân',
                            style: TextStyle(
                              fontSize: 19,
                              height: 1.2,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 451,
                      child: LayoutBuilder(
                        builder: (context, box) {
                          final w = box.maxWidth;
                          Widget coin(int i, double x, double y) => Positioned(
                            left: w * x - 32,
                            top: y - 28,
                            child: Tooltip(
                              message: i == 0
                                  ? 'Học tiếp bài 1'
                                  : 'Bài ${i + 1}',
                              child: Semantics(
                                button: true,
                                expanded: selected == i,
                                child: SizedBox(
                                  key: nodeKeys[i],
                                  width: 64,
                                  height: 56,
                                  child: _coin(
                                    i == 0
                                        ? const Icon(
                                            Icons.play_arrow_rounded,
                                            color: Colors.white,
                                            size: 34,
                                          )
                                        : Text(
                                            '0${i + 1}',
                                            style: const TextStyle(
                                              fontSize: 21,
                                            ),
                                          ),
                                    i == 0
                                        ? const [
                                            Color(0xffffb12f),
                                            Color(0xffff7500),
                                          ]
                                        : const [
                                            Color(0xffffda36),
                                            Color(0xffffae00),
                                          ],
                                    () => setState(
                                      () => selected = selected == i ? null : i,
                                    ),
                                    ring: i == 0,
                                    focusNode: nodeFocus[i],
                                  ),
                                ),
                              ),
                            ),
                          );
                          return Stack(
                            clipBehavior: Clip.none,
                            children: [
                              const Positioned.fill(
                                child: CustomPaint(painter: _LearningTrail()),
                              ),
                              Positioned(
                                left: w * .5 - 32,
                                top: 15,
                                width: 64,
                                height: 56,
                                child: Tooltip(
                                  message: 'Đã ôn tập',
                                  child: _coin(
                                    const Icon(
                                      Icons.check_rounded,
                                      size: 38,
                                      color: Colors.white,
                                    ),
                                    const [
                                      Color(0xff58ce8f),
                                      Color(0xff22a36a),
                                    ],
                                    () => showFinzPanel(
                                      context,
                                      title: 'Đã ôn tập',
                                      description:
                                          'Mỗi bài có thể nhận tối đa 15 XP.',
                                    ),
                                    green: true,
                                  ),
                                ),
                              ),
                              Positioned(
                                left: w * .63,
                                top: 25,
                                child: const Text(
                                  'Đã ôn tập\nHoàn tất',
                                  style: TextStyle(
                                    fontSize: 12,
                                    height: 1.3,
                                    color: FinzDesign.green,
                                  ),
                                ),
                              ),
                              coin(0, .16, 148),
                              Positioned(
                                left: w * .16 - 12,
                                top: 190,
                                child: const Text(
                                  '01',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Color(0xff8c470b),
                                  ),
                                ),
                              ),
                              coin(1, .80, 283),
                              coin(2, .43, 393),
                              const Positioned(
                                right: 10,
                                top: 323,
                                child: Text(
                                  'Bài tiếp theo',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Color(0xff87572b),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                    FinzCard(
                      colors: const [Color(0xffffe576), Color(0xffffc64d)],
                      shadow: const Color(0xffe68700),
                      radius: 26,
                      child: Stack(
                        children: [
                          const Positioned(
                            right: -12,
                            bottom: -10,
                            child: FinzArt('asset_04.png', size: 132),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                '7 ngày tự lập',
                                style: TextStyle(fontSize: 20),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Tổ Ong · Chơi thử',
                                style: TextStyle(fontSize: 14),
                              ),
                              const SizedBox(height: 14),
                              FinzButton(
                                label: 'Vào Tổ Ong →',
                                onPressed: widget.onHive,
                                compact: true,
                                colors: const [
                                  Color(0xfffffaeb),
                                  Color(0xfffffaeb),
                                ],
                                foreground: const Color(0xff155db2),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (selected != null) _popover(context, constraints),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _coin(
    Widget child,
    List<Color> colors,
    VoidCallback onTap, {
    bool ring = false,
    bool green = false,
    FocusNode? focusNode,
  }) => TapRegion(
    groupId: focusNode == null ? null : this,
    child: DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          if (ring) const BoxShadow(color: Color(0xffffebad), spreadRadius: 9),
          BoxShadow(
            color: green ? const Color(0xff198258) : const Color(0xffdf8700),
            offset: const Offset(0, 6),
          ),
          const BoxShadow(
            color: Color(0x208f490e),
            blurRadius: 12,
            offset: Offset(0, 10),
          ),
        ],
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: colors,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          focusNode: focusNode,
          child: Center(child: child),
        ),
      ),
    ),
  );

  Widget _popover(BuildContext context, BoxConstraints constraints) {
    final i = selected!, lesson = widget.repository.lessons[i];
    final root = rootKey.currentContext!.findRenderObject() as RenderBox;
    final node = nodeKeys[i].currentContext!.findRenderObject() as RenderBox;
    final pos = root.globalToLocal(node.localToGlobal(Offset.zero));
    final width = math.min(266.0, constraints.maxWidth - 28);
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final height = 180 * scale;
    final above =
        pos.dy + node.size.height + 22 + height > constraints.maxHeight &&
        pos.dy > height + 24;
    final left = (pos.dx + 32 - width / 2).clamp(
      14.0,
      constraints.maxWidth - width - 14,
    );
    final top = (above ? pos.dy - height - 19 : pos.dy + node.size.height + 22)
        .clamp(8.0, math.max(8.0, constraints.maxHeight - height - 8));
    return Positioned(
      left: left,
      top: top.toDouble(),
      width: width,
      child: TapRegion(
        groupId: this,
        onTapOutside: (_) => close(),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: (pos.dx + 32 - left - 9).clamp(12.0, width - 30).toDouble(),
              top: above ? null : -8,
              bottom: above ? -8 : null,
              child: Transform.rotate(
                angle: math.pi / 4,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: above
                        ? const Color(0xffffb414)
                        : const Color(0xffffda39),
                  ),
                  child: const SizedBox(width: 18, height: 18),
                ),
              ),
            ),
            FinzCard(
              colors: const [Color(0xffffda39), Color(0xffffb414)],
              shadow: const Color(0xffdd8500),
              radius: 20,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Bài 0${lesson.number} · ${lesson.status}',
                    style: const TextStyle(fontSize: 17),
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: LinearProgressIndicator(
                      value: lesson.progress,
                      minHeight: 9,
                      color: const Color(0xffff7100),
                      backgroundColor: const Color(0xfff6df99),
                      semanticsLabel: 'Tiến độ bài học',
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(lesson.caption, style: const TextStyle(fontSize: 13)),
                  const SizedBox(height: 10),
                  FinzButton(
                    autofocus: true,
                    label: lesson.action,
                    onPressed: () {
                      close();
                      showFinzPanel(
                        context,
                        title: lesson.title,
                        description: lesson.description,
                      );
                    },
                    colors: const [Color(0xffd45100), Color(0xffb13a00)],
                    foreground: Colors.white,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LearningTrail extends CustomPainter {
  const _LearningTrail();
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 360, size.height / 485);
    final path = Path()
      ..moveTo(180, 43)
      ..cubicTo(108, 43, 58, 92, 58, 159)
      ..cubicTo(58, 226, 90, 304, 288, 304)
      ..cubicTo(310, 389, 154, 354, 154, 423)
      ..quadraticBezierTo(154, 465, 180, 485);
    final dots = Paint()
      ..color = const Color(0xfff2d4a0)
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 9;
    for (final metric in path.computeMetrics()) {
      for (double d = 0; d < metric.length; d += 19) {
        canvas.drawCircle(metric.getTangentForOffset(d)!.position, 4.6, dots);
      }
    }
    canvas.restore();
    final ghost = Paint()
      ..color = const Color(0x29ce872c)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.6;
    canvas.save();
    canvas.translate(size.width * .65, 185);
    canvas.rotate(.18);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-44, -30, 84, 52),
        const Radius.circular(10),
      ),
      ghost,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(14, -10, 33, 21),
        const Radius.circular(9),
      ),
      ghost,
    );
    canvas.drawCircle(const Offset(24, 0), 2, ghost);
    canvas.drawCircle(const Offset(-42, -50), 16, ghost);
    canvas.restore();
    canvas.save();
    canvas.translate(size.width * .2, 320);
    canvas.rotate(-.18);
    for (var j = 0; j < 3; j++) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(-32 + j * 23, -j * 12.0, 12, 26 + j * 12.0),
          const Radius.circular(2),
        ),
        ghost,
      );
    }
    canvas.drawPath(
      Path()
        ..moveTo(-39, 34)
        ..lineTo(39, 34)
        ..moveTo(-35, -15)
        ..lineTo(-12, -33)
        ..lineTo(0, -27)
        ..lineTo(28, -48),
      ghost,
    );
    canvas.restore();
    canvas.save();
    canvas.translate(size.width * .76, 395);
    canvas.rotate(.22);
    canvas.drawOval(const Rect.fromLTWH(-23, -7, 46, 14), ghost);
    canvas.drawArc(
      const Rect.fromLTWH(-23, 6, 46, 14),
      0,
      math.pi,
      false,
      ghost,
    );
    canvas.drawArc(
      const Rect.fromLTWH(-23, 13, 46, 14),
      0,
      math.pi,
      false,
      ghost,
    );
    canvas.drawLine(const Offset(-23, 0), const Offset(-23, 20), ghost);
    canvas.drawLine(const Offset(23, 0), const Offset(23, 20), ghost);
    canvas.drawCircle(const Offset(23, -12), 15, ghost);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_LearningTrail oldDelegate) => false;
}
