import 'dart:async';
import 'dart:convert';

import 'package:finz_mobile/demo/hive/hive_controller.dart';
import 'package:finz_mobile/demo/hive/hive_store.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _DelayedHiveStore implements HiveStore {
  _DelayedHiveStore(this.readCompleter);
  final Completer<String?> readCompleter;
  int writes = 0;

  @override
  Future<String?> read() => readCompleter.future;

  @override
  Future<void> write(String json) async {
    writes++;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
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
  test('restore blocks mutations until async read completes', () async {
    final saved = HiveController();
    saved.split(300, 150);
    saved.nextDay();
    saved.pay(HiveExpense.food);
    final snapshot = jsonEncode(saved.toJson());
    saved.dispose();

    final completer = Completer<String?>();
    final store = _DelayedHiveStore(completer);
    final c = HiveController(store: store);
    final restoring = c.restore();

    expect(c.ready, false);
    expect(c.split(0, 0), false);
    expect(c.nextDay(), false);
    expect(c.setRoom(1), false);
    c.chooseGender('Nam');
    c.toggleLike();
    c.reset();
    expect(c.day, 1);
    expect(c.planned, false);
    expect(c.gender, 'Nữ');
    expect(c.money, [550, 300, 150]);
    expect(store.writes, 0);

    completer.complete(snapshot);
    await restoring;

    expect(c.ready, true);
    expect(c.day, 2);
    expect(c.food, true);
    expect(c.money, [350, 300, 150]);
    expect(store.writes, 0);
    c.dispose();
  });
  test('PreferencesHiveStore rejects false setString and retry preserves new state', () async {
    const channel = MethodChannel('plugins.flutter.io/shared_preferences');
    const prefKey = 'flutter.${PreferencesHiveStore.key}';
    final initial = HiveController();
    final backing = <String, Object>{prefKey: jsonEncode(initial.toJson())};
    initial.dispose();
    var failWrites = false;

    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (call) async {
      switch (call.method) {
        case 'getAll':
          return Map<String, Object>.from(backing);
        case 'getAllWithParameters':
          final args = call.arguments as Map<Object?, Object?>;
          final prefix = args['prefix'] as String? ?? '';
          return {
            for (final entry in backing.entries)
              if (entry.key.startsWith(prefix)) entry.key: entry.value,
          };
        case 'setString':
          if (failWrites) return false;
          final args = call.arguments as Map<Object?, Object?>;
          backing[args['key'] as String] = args['value'] as String;
          return true;
        default:
          return null;
      }
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();

    final store = PreferencesHiveStore();
    final c = HiveController(store: store);
    await c.restore();
    expect(c.day, 1);
    expect(c.planned, false);

    failWrites = true;
    expect(c.split(300, 150), true);
    expect(c.nextDay(), true);
    await c.flush();

    expect(c.saveFailed, true);
    expect(c.hasUnsavedChanges, true);
    expect(c.warning, isNotNull);
    expect(c.day, 2);
    expect(c.planned, true);

    final persistedWhileFailed =
        jsonDecode(backing[prefKey] as String) as Map<String, dynamic>;
    expect(persistedWhileFailed['day'], 1);
    expect(persistedWhileFailed['planned'], false);
    expect(
      (jsonDecode((await store.read())!) as Map<String, dynamic>)['day'],
      1,
    );

    failWrites = false;
    expect(await c.retrySave(), true);
    expect(c.saveFailed, false);
    expect(c.hasUnsavedChanges, false);
    expect(c.warning, isNull);

    final restored = HiveController(store: store);
    await restored.restore();
    expect(restored.day, 2);
    expect(restored.planned, true);
    expect(restored.money, [550, 300, 150]);
    c.dispose();
    restored.dispose();
  });
}
