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
    await (await SharedPreferences.getInstance()).setString(key, json);
  }
}
