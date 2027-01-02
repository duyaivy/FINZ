import 'dart:convert';
import 'dart:io';
import 'dart:ui' show Size;

import 'package:finz_mobile/demo/hive/hive_scene.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final maps = (jsonDecode(
    File('assets/game/rooms.json').readAsStringSync(),
  ) as List).map((d) => HiveMap(Map<String, dynamic>.from(d))).toList();
  test('projection roundtrips original ground coordinates for all rooms', () {
    for (final map in maps) {
      for (final p in const [
        Offset(0, 0),
        Offset(.53, 1.93),
        Offset(-1, 1),
        Offset(2, -1),
      ]) {
        expect((map.unproject(map.project(p)) - p).distance, lessThan(.00001));
      }
    }
  });
  test(
    'native path reaches each original hotspot without crossing obstacles',
    () {
      for (final map in maps) {
        for (final spot in (map.data['spots'] as Map).values) {
          final target = Offset(
            (spot['tx'] as num).toDouble(),
            (spot['tz'] as num).toDouble(),
          );
          final route = map.route(const Offset(.53, 1.93), target);
          expect(route, isNotEmpty);
          expect((route.last - target).distance, lessThan(.4));
          expect(route.every(map.valid), true);
        }
      }
    },
  );
  test('out of bounds target resolves to reachable floor, never off-map', () {
    final route = maps.first.route(
      const Offset(.53, 1.93),
      const Offset(99, 99),
    );
    expect(route, isNotEmpty);
    expect(route.every(maps.first.valid), true);
  });
  test('overview unscales floor taps around the viewport center', () {
    const viewport = Size(390, 800),
        worldPixel = Offset(380, 460),
        center = Offset(195, 400);
    final rendered = center + (worldPixel - center) * .73;
    expect(
      (HiveMap.unscale(rendered, viewport, .73) - worldPixel).distance,
      lessThan(.0001),
    );
    expect(HiveMap.unscale(center, viewport, .73), center);
  });
}
