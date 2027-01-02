import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'hive_controller.dart';

class HiveMap {
  static Offset unscale(Offset point, Size viewport, double scale) {
    final center = Offset(viewport.width / 2, viewport.height / 2);
    return center + (point - center) / scale;
  }

  HiveMap(this.data);
  final Map<String, dynamic> data;
  late final List<Rect> walls = (data['walls'] as List)
      .map(
        (a) => Rect.fromLTRB(
          (a[0] as num).toDouble(),
          (a[2] as num).toDouble(),
          (a[1] as num).toDouble(),
          (a[3] as num).toDouble(),
        ),
      )
      .toList();
  Offset _point(dynamic p) =>
      Offset((p[0] as num).toDouble(), (p[1] as num).toDouble());
  Offset project(Offset world) {
    final o = _point(data['origin']),
        x = _point(data['axisX']) - o,
        z = _point(data['axisZ']) - o;
    return o + x * world.dx + z * world.dy;
  }

  Offset unproject(Offset normalized) {
    final o = _point(data['origin']),
        x = _point(data['axisX']) - o,
        z = _point(data['axisZ']) - o,
        p = normalized - o,
        det = x.dx * z.dy - z.dx * x.dy;
    return Offset(
      (p.dx * z.dy - z.dx * p.dy) / det,
      (x.dx * p.dy - p.dx * x.dy) / det,
    );
  }

  bool valid(Offset p) =>
      p.dx.abs() < 3.66 &&
      p.dy.abs() < 3.66 &&
      !walls.any((r) => r.contains(p));

  /// Local deterministic BFS, same grid step and nearest reachable fallback as JS.
  List<Offset> route(Offset start, Offset destination) {
    final queue = <List<Offset>>[
          [start],
        ],
        seen = <String>{};
    List<Offset> best = [];
    var distance = double.infinity;
    for (var i = 0; i < queue.length && i < 3000; i++) {
      final path = queue[i], at = path.last, d = (at - destination).distance;
      if (d < distance) {
        distance = d;
        best = path.skip(1).toList();
      }
      if (d < .19) break;
      for (final delta in const [
        Offset(1, 0),
        Offset(0, 1),
        Offset(-1, 0),
        Offset(0, -1),
        Offset(1, 1),
        Offset(-1, 1),
        Offset(1, -1),
        Offset(-1, -1),
      ]) {
        final next = at + delta * .22,
            key = '${(next.dx * 5).round()}:${(next.dy * 5).round()}';
        if (!seen.contains(key) &&
            valid(next) &&
            valid(Offset(next.dx, at.dy)) &&
            valid(Offset(at.dx, next.dy))) {
          seen.add(key);
          queue.add([...path, next]);
        }
      }
    }
    return best;
  }
}

class HiveScene extends StatefulWidget {
  const HiveScene({
    required this.controller,
    required this.onAction,
    required this.overview,
    this.paused = false,
    super.key,
  });
  final HiveController controller;
  final ValueChanged<String> onAction;
  final bool overview;
  final bool paused;
  @override
  State<HiveScene> createState() => _HiveSceneState();
}

class _HiveSceneState extends State<HiveScene>
    with SingleTickerProviderStateMixin {
  HiveMap? map;
  final sceneKey = GlobalKey();
  Offset position = const Offset(.53, 1.93);
  late final motion = AnimationController(vsync: this)
    ..addListener(_move)
    ..addStatusListener((status) {
      if (status == AnimationStatus.completed && _target != null) {
        final key = _target!;
        _target = null;
        widget.onAction(key);
      }
    });
  List<Offset> _path = [];
  String? _target;
  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant HiveScene oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.paused && !oldWidget.paused) {
      motion.stop(canceled: false);
    }
    if (!widget.paused &&
        oldWidget.paused &&
        _path.length > 1 &&
        motion.value < 1) {
      motion.forward();
    }
  }

  Future<void> _load() async {
    final json = jsonDecode(
      await rootBundle.loadString('assets/game/rooms.json'),
    ) as List;
    if (mounted) {
      setState(
        () => map = HiveMap(
          Map<String, dynamic>.from(json[widget.controller.room]),
        ),
      );
    }
  }

  void _move() {
    if (_path.length < 2) return;
    final index = motion.value * (_path.length - 1),
        i = math.min(index.floor(), _path.length - 2);
    setState(() => position = Offset.lerp(_path[i], _path[i + 1], index - i)!);
  }

  void walk(Offset point, {String? key}) {
    if (widget.paused) return;
    motion.stop(canceled: false);
    _target = null;
    final route = map!.route(position, point);
    if (route.isEmpty) {
      if (key != null) widget.onAction(key);
      return;
    }
    _target = key;
    _path = [position, ...route];
    final distance = route.asMap().entries.fold<double>(
      0,
      (a, e) =>
          a + (e.value - (e.key == 0 ? position : route[e.key - 1])).distance,
    );
    motion.duration = MediaQuery.disableAnimationsOf(context)
        ? const Duration(milliseconds: 1)
        : Duration(
            milliseconds: math.max(150, (distance / 4.4 * 1000).round()),
          );
    motion.forward(from: 0);
  }

  @override
  void dispose() {
    motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      if (map == null) return const Center(child: CircularProgressIndicator());
      final projected = map!.project(position),
          w = box.maxWidth,
          h = box.maxHeight;
      final pan = Offset(
        -(projected.dx - .5) * w * 1.5,
        -(projected.dy - .57) * h * .75,
      );
      final actorSize = h * .186;
      final spots = map!.data['spots'] as Map;
      return ClipRect(
        child: GestureDetector(
          key: const Key('hive-map'),
          behavior: HitTestBehavior.opaque,
          onTapUp: (d) {
            final render =
                sceneKey.currentContext!.findRenderObject() as RenderBox;
            final actualScale =
                (render.localToGlobal(Offset(w, 0)).dx -
                    render.localToGlobal(Offset.zero).dx) /
                w;
            final p =
                HiveMap.unscale(d.localPosition, Size(w, h), actualScale) - pan;
            walk(map!.unproject(Offset((p.dx + w / 2) / (w * 2), p.dy / h)));
          },
          child: AnimatedScale(
            scale: widget.overview ? .73 : 1,
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 300),
            child: Stack(
              key: sceneKey,
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: -w / 2 + pan.dx,
                  top: pan.dy,
                  width: w * 2,
                  height: h,
                  child: Image.asset(
                    'assets/game/room_${widget.controller.room}${widget.controller.room == 0 && widget.controller.day > 1 ? '_day_${widget.controller.day}' : ''}.png',
                    fit: BoxFit.fill,
                    excludeFromSemantics: true,
                  ),
                ),
                Positioned(
                  left: projected.dx * w * 2 - w / 2 - actorSize / 2 + pan.dx,
                  top:
                      projected.dy * h -
                      actorSize * .88 +
                      pan.dy -
                      (motion.isAnimating
                          ? math.sin(motion.value * math.pi * 18).abs() * 3
                          : 0),
                  width: actorSize,
                  height: actorSize,
                  child: Image.asset(
                    'assets/game/actor_${widget.controller.gender == 'Nữ' ? 0 : 1}.png',
                    excludeFromSemantics: true,
                  ),
                ),
                for (final entry in spots.entries)
                  _hotspot(
                    entry.key as String,
                    Map<String, dynamic>.from(entry.value),
                    w,
                    h,
                    pan,
                  ),
              ],
            ),
          ),
        ),
      );
    },
  );
  Widget _hotspot(
    String key,
    Map<String, dynamic> spot,
    double w,
    double h,
    Offset pan,
  ) {
    final screen = spot['screen'] as List,
        x = ((screen[0] as num) * w * 2 - w / 2 + pan.dx).clamp(25.0, w - 25),
        y = ((screen[1] as num) * h + pan.dy).clamp(110.0, h - 100);
    final c = widget.controller,
        target = switch (c.day) {
          1 => 'wallet',
          2 => c.cart ? 'checkout' : 'basket',
          3 => 'phones',
          4 => 'friend',
          5 =>
            c.job == 2
                ? 'milk'
                : c.job == 3
                ? 'friend'
                : 'work',
          6 => 'phone',
          _ => 'end',
        };
    return Positioned(
      left: x - 20,
      top: y - 20,
      child: Tooltip(
        message: spot['label'] as String,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () => walk(
              Offset(
                (spot['tx'] as num).toDouble(),
                (spot['tz'] as num).toDouble(),
              ),
              key: key,
            ),
            child: Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: key == target
                    ? const Color(0xffffbd36)
                    : const Color(0xfffffaf0),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: const [
                  BoxShadow(color: Color(0xffc98445), offset: Offset(0, 3)),
                  BoxShadow(
                    color: Color(0x26643100),
                    blurRadius: 12,
                    offset: Offset(0, 5),
                  ),
                ],
              ),
              child: Text(
                const {
                      'rest': '💤',
                      'wallet': '👛',
                      'phone': '📱',
                      'end': '📅',
                      'basket': '🛒',
                      'phones': '🎧',
                      'checkout': '🧾',
                      'friend': '💬',
                      'work': '☕',
                      'milk': '🥛',
                    }[key] ??
                    '✦',
                style: const TextStyle(fontSize: 17),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
