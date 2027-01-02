import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/services.dart';

import 'package:material_ui/material_ui.dart';

import '../../shell/design_system.dart';
import 'hive_controller.dart';

class HiveLobby extends StatelessWidget {
  const HiveLobby({required this.controller, required this.onPlay, super.key});
  final HiveController controller;
  final VoidCallback onPlay;
  static const titles = ['Tiết kiệm', 'Đầu tư', 'Chi tiêu', 'Nợ', 'Bảo hiểm'];
  static const lessons = [
    'Tiền của bạn đang đi đâu mỗi tháng?',
    'Vì sao bạn thường mua sai thời điểm?',
    'Bạn đang kiểm soát tiền hay bị tiền kiểm soát?',
    'Vì sao nhiều người trẻ bị cuốn vào nợ sớm?',
    'Một biến cố bất ngờ có thể phá kế hoạch tài chính của bạn thế nào?',
  ];
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: controller,
    builder: (context, _) => DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xfffffdf5), Color(0xfffff6e6)],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 18, 14, 31),
        child: Column(
          children: [
            FinzHeader(energy: controller.energy),
            Expanded(
              child: LayoutBuilder(
                builder: (context, box) {
                  final width = math.min(
                    box.maxWidth,
                    math.max(248.0, box.maxHeight / 1.45),
                  );
                  final height = width * 1.45;
                  return Center(
                    child: SizedBox(
                      width: width,
                      height: height,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          for (final i in [0, 1, 3, 4, 2])
                            Positioned(
                              left:
                                  width * ([.25, .75, .5, .25, .75][i]) -
                                  width * .493 / 2,
                              top:
                                  height *
                                      ([.1975, .1975, .5, .8025, .8025][i]) -
                                  height * .3926 / 2,
                              width: width * .493,
                              height: height * .3926,
                              child: _nest(context, i, width),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            if (!controller.ready)
              const Text(
                'Đang tải tiến độ đã lưu...',
                style: TextStyle(fontSize: 11, color: FinzDesign.muted),
              ),
            if (controller.warning != null)
              Row(
                children: [
                  Expanded(
                    child: Text(
                      controller.warning!,
                      style: const TextStyle(
                        fontSize: 11,
                        color: FinzDesign.muted,
                      ),
                    ),
                  ),
                  if (controller.saveFailed)
                    TextButton(
                      onPressed: controller.retrySave,
                      child: const Text('Thử lại'),
                    ),
                ],
              ),
          ],
        ),
      ),
    ),
  );
  Widget _nest(BuildContext context, int i, double width) {
    final locked = i != 2;
    final color = const [
      Color(0xffa9e6ce),
      Color(0xffb8dafa),
      Color(0xffffad29),
      Color(0xffffc6af),
      Color(0xffdac5ff),
    ][i];
    return Tooltip(
      message: '${titles[i]} · ${locked ? 'Chưa mở' : 'Đã mở'}',
      child: Semantics(
        button: true,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            customBorder: const _HexBorder(),
            onTap: locked
                ? () => showFinzPanel(
                    context,
                    title: titles[i],
                    description: 'Hoàn thành bài “${lessons[i]}” để mở tổ này.',
                    eyebrow: 'TỔ CHƯA MỞ',
                  )
                : controller.ready
                ? onPlay
                : null,
            child: CustomPaint(
              painter: _HexPainter(color, i == 2),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    height: width * .32,
                    child: Opacity(
                      opacity: locked ? .53 : 1,
                      child: _FloatArt(
                        enabled: !locked,
                        child: i == 0
                            ? const FinzArt('asset_05.png')
                            : BeeSprite(
                                i == 1
                                    ? 0
                                    : i == 2
                                    ? 1
                                    : i == 3
                                    ? 2
                                    : 3,
                              ),
                      ),
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: width * .026,
                      vertical: width * .01,
                    ),
                    decoration: BoxDecoration(
                      color: locked
                          ? const Color(0xbdfffdf4)
                          : const Color(0xffff8415),
                      borderRadius: BorderRadius.circular(40),
                      border: Border.all(color: Colors.white, width: 1.2),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x22854410),
                          offset: Offset(0, 2),
                          blurRadius: 3,
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          locked
                              ? Icons.lock_rounded
                              : Icons.account_balance_wallet_outlined,
                          size: width * .04,
                          color: locked
                              ? const Color(0xff906b50)
                              : Colors.white,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          titles[i],
                          style: TextStyle(
                            fontSize: width * (i == 2 ? .043 : .04),
                            color: locked
                                ? const Color(0xff766451)
                                : Colors.white,
                          ),
                        ),
                      ],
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
}

/// Clip the original 2×2 sprite sheet natively; no resampling/cropping source file.
class BeeSprite extends StatefulWidget {
  const BeeSprite(this.quadrant, {super.key});
  final int quadrant;
  @override
  State<BeeSprite> createState() => _BeeSpriteState();
}

class _BeeSpriteState extends State<BeeSprite> {
  static final Future<ui.Image> atlas = _load();
  static Future<ui.Image> _load() async {
    final bytes = await rootBundle.load('assets/prototype/asset_06.png');
    final codec = await ui.instantiateImageCodec(bytes.buffer.asUint8List());
    return (await codec.getNextFrame()).image;
  }

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 1,
    child: FutureBuilder<ui.Image>(
      future: atlas,
      builder: (context, snapshot) => snapshot.hasData
          ? CustomPaint(
              painter: _SpritePainter(snapshot.data!, widget.quadrant),
            )
          : const SizedBox.shrink(),
    ),
  );
}

class _SpritePainter extends CustomPainter {
  const _SpritePainter(this.image, this.quadrant);
  final ui.Image image;
  final int quadrant;
  @override
  void paint(Canvas canvas, Size size) {
    final w = image.width / 2, h = image.height / 2;
    canvas.drawImageRect(
      image,
      Rect.fromLTWH((quadrant % 2) * w, (quadrant ~/ 2) * h, w, h),
      Offset.zero & size,
      Paint()..filterQuality = FilterQuality.medium,
    );
  }

  @override
  bool shouldRepaint(_SpritePainter old) =>
      old.image != image || old.quadrant != quadrant;
}

class _FloatArt extends StatefulWidget {
  const _FloatArt({required this.child, required this.enabled});
  final Widget child;
  final bool enabled;
  @override
  State<_FloatArt> createState() => _FloatArtState();
}

class _FloatArtState extends State<_FloatArt>
    with SingleTickerProviderStateMixin {
  late final animation = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  );
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.enabled && !MediaQuery.disableAnimationsOf(context)) {
      if (!animation.isAnimating) animation.repeat(reverse: true);
    } else {
      animation.stop();
      animation.value = 0;
    }
  }

  @override
  void dispose() {
    animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: animation,
    child: widget.child,
    builder: (context, child) => Transform.translate(
      offset: Offset(0, -6 * Curves.easeInOut.transform(animation.value)),
      child: child,
    ),
  );
}

Path _hex(Size size) {
  final p = Path()
    ..moveTo(80, 4)
    ..quadraticBezierTo(87, 0, 94, 4)
    ..lineTo(166, 45)
    ..quadraticBezierTo(173, 49, 173, 57)
    ..lineTo(173, 143)
    ..quadraticBezierTo(173, 151, 166, 155)
    ..lineTo(94, 196)
    ..quadraticBezierTo(87, 200, 80, 196)
    ..lineTo(8, 155)
    ..quadraticBezierTo(1, 151, 1, 143)
    ..lineTo(1, 57)
    ..quadraticBezierTo(1, 49, 8, 45)
    ..close();
  return p.transform(
    Matrix4.diagonal3Values(size.width / 174, size.height / 200, 1).storage,
  );
}

class _HexPainter extends CustomPainter {
  const _HexPainter(this.color, this.active);
  final Color color;
  final bool active;
  @override
  void paint(Canvas canvas, Size size) {
    final path = _hex(size);
    canvas.drawShadow(path, const Color(0x65895221), 8, true);
    canvas.save();
    canvas.translate(0, 8);
    canvas.drawPath(
      path,
      Paint()
        ..color = active
            ? const Color(0xffdc7206)
            : Color.lerp(color, const Color(0xff632d03), .18)!,
    );
    canvas.restore();
    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            active ? const Color(0xfffff4a4) : const Color(0xfff9fffc),
            color,
          ],
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xe6ffffff)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );
  }

  @override
  bool shouldRepaint(_HexPainter old) =>
      old.color != color || old.active != active;
}

class _HexBorder extends ShapeBorder {
  const _HexBorder();
  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;
  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      _hex(rect.size).shift(rect.topLeft);
  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      getOuterPath(rect);
  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {}
  @override
  ShapeBorder scale(double t) => this;
}
