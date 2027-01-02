import 'package:finz_mobile/demo/hive/hive_controller.dart';
import 'package:flutter_test/flutter_test.dart';

import 'dart:convert';

import 'package:finz_mobile/demo/hive/hive_store.dart';

void main() {
  test('split conserves one million and rejects invalid allocations', () {
    final c = HiveController();
    expect(c.split(300, 150), true);
    expect(c.money, [550, 300, 150]);
    expect(c.transfer(1, 0, 200), true);
    expect(c.money, [750, 100, 150]);
    expect(c.transfer(1, 0, 101), false);
    expect(c.transfer(0, 0, 10), false);
    expect(c.transfer(0, 2, -1), false);
    expect(c.money, [750, 100, 150]);
    expect(c.split(0, 0), false);
    c.dispose();
  });
  test('cannot advance without planning; plan rejects overspending', () {
    final c = HiveController();
    expect(c.nextDay(), false);
    expect(c.split(900, 200), false);
    expect(c.split(300, 150), true);
    expect(c.nextDay(), true);
    expect(c.day, 2);
    c.dispose();
  });
  test(
    'payments are idempotent and final goal accounts for outstanding bills',
    () {
      final c = HiveController();
      c.split(300, 150);
      c.nextDay();
      expect(c.pay(HiveExpense.food), true);
      expect(c.pay(HiveExpense.food), false);
      expect(c.money, [350, 300, 150]);
      c.nextDay();
      expect(c.pay(HiveExpense.headphones), false);
      c.toggleLike();
      expect(c.liked, true);
      c.nextDay();
      c.nextDay();
      expect(c.startShift(), true);
      expect(c.nextDay(), false);
      expect(c.setRoom(0), false);
      expect(c.pourCoffee(), true);
      expect(c.addMilk(), true);
      expect(c.serveCoffee(), true);
      expect(c.serveCoffee(), false);
      expect(c.worked, true);
      expect(c.energy, 75);
      c.nextDay();
      expect(c.transfer(1, 0, 100), true);
      expect(c.pay(HiveExpense.repair), true);
      c.nextDay();
      c.nextDay();
      expect(c.done, true);
      expect(c.goalMet, true);
      expect(c.debt, 0);
      expect(c.money, [200, 200, 150]);
      expect(c.nextDay(), false);
      expect(c.pay(HiveExpense.friend), false);
      c.dispose();
    },
  );
  test(
    'rest once per day, week failure, reset restores exact initial fixture',
    () {
      final c = HiveController();
      expect(c.rest(), true);
      expect(c.energy, 90);
      expect(c.rest(), false);
      c.split(0, 0);
      for (var i = 0; i < 7; i++) {
        c.nextDay();
      }
      expect(c.goalMet, false);
      expect(c.debt, 600);
      expect(c.energy, 100);
      c.reset();
      expect(c.day, 1);
      expect(c.money, [550, 300, 150]);
      expect(c.planned, false);
      expect(c.energy, 80);
      expect(c.ledger, isEmpty);
      c.dispose();
    },
  );
  test('persist and restore wallet, day, room and shift; corrupt JSON resets safely', () async {
    final store = MemoryHiveStore();
    final c = HiveController(store: store);
    await c.restore();
    c.split(300, 150);
    c.nextDay();
    c.pay(HiveExpense.food);
    c.setRoom(1);
    await c.flush();
    final restored = HiveController(store: store);
    await restored.restore();
    expect(restored.day, 2);
    expect(restored.money, [350, 300, 150]);
    expect(restored.room, 1);
    expect(restored.food, true);
    store.value = '{"version":1,"day":99}';
    final invalid = HiveController(store: store);
    await invalid.restore();
    expect(invalid.day, 1);
    expect(invalid.money, [550, 300, 150]);
    expect(invalid.warning, isNotNull);
    c.dispose();
    restored.dispose();
    invalid.dispose();
  });
  test(
    'rejects corrupt ledger and money inconsistent with completed purchases',
    () async {
      final store = MemoryHiveStore(), initial = HiveController();
      final corrupt = initial.toJson();
      corrupt['ledger'] = [
        {
          'day': 1,
          'text': 'invalid',
          'money': ['bad'],
        },
      ];
      store.value = jsonEncode(corrupt);
      final c = HiveController(store: store);
      await c.restore();
      expect(c.warning, isNotNull);
      expect(c.ledger, isEmpty);
      final minted = initial.toJson();
      minted['money'] = [650, 300, 150];
      store.value = jsonEncode(minted);
      final other = HiveController(store: store);
      await other.restore();
      expect(other.warning, isNotNull);
      expect(other.money, [550, 300, 150]);
      initial.dispose();
      c.dispose();
      other.dispose();
    },
  );
  test(
    '201 legitimate journal entries survive restore without resetting progress',
    () async {
      final store = MemoryHiveStore();
      final saved = HiveController(store: store);
      saved.split(300, 150);
      for (var i = 0; i < 200; i++) {
        expect(saved.transfer(i.isEven ? 0 : 1, i.isEven ? 1 : 0, 1), true);
      }
      await saved.flush();
      final restored = HiveController(store: store);
      await restored.restore();
      expect(restored.warning, isNull);
      expect(restored.planned, true);
      expect(restored.ledger.length, 201);
      expect(restored.money, [550, 300, 150]);
      saved.dispose();
      restored.dispose();
    },
  );
}
