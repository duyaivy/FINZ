import 'package:shared_preferences/shared_preferences.dart';

abstract interface class HiveStore {
  Future<String?> read();
  Future<void> write(String json);
}

class MemoryHiveStore implements HiveStore {
  String? value;
  @override
  Future<String?> read() async => value;
  @override
  Future<void> write(String json) async {
    value = json;
  }
}

class PreferencesHiveStore implements HiveStore {
  static const key = 'finz.demo.hive.v1';
  @override
  Future<String?> read() async =>
      (await SharedPreferences.getInstance()).getString(key);
  @override
  Future<void> write(String json) async {
    final prefs = await SharedPreferences.getInstance();
    final saved = await prefs.setString(key, json);
    if (!saved) {
      // SharedPreferences caches writes before platform commit; reload drops stale memory state.
      try {
        await prefs.reload();
      } catch (_) {}
      throw StateError('SharedPreferences.setString returned false');
    }
  }
}
