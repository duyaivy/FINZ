import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'hive_store.dart';

enum HiveExpense {
  food(200, 'Thực phẩm cả tuần', 2),
  repair(400, 'Sửa xe', 6),
  headphones(450, 'Tai nghe', 3),
  friend(250, 'Gặp bạn tại quán', 4);

  const HiveExpense(this.cost, this.title, this.firstDay);
  final int cost;
  final String title;
  final int firstDay;
}

String hiveCash(int thousands) =>
    '${(thousands * 1000).toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => '.')} ₫';

/// Exact mock rules from #playfield. No HTTP, XP rewards or Real Quest.
class HiveController extends ChangeNotifier {
  HiveController({HiveStore? store}) : _store = store ?? MemoryHiveStore();
  final HiveStore _store;
  int day = 1, energy = 80, happiness = 70, room = 0, job = 0, restedDay = 0;
  List<int> _money = [550, 300, 150];
  List<int> get money => List.unmodifiable(_money);
  bool planned = false,
      food = false,
      repair = false,
      bought = false,
      met = false,
      worked = false,
      liked = false,
      cart = false,
      done = false;
  String gender = 'Nữ';
  String? warning;
  bool ready = false,
      _restoring = false,
      _saveFailed = false,
      _disposed = false;
  bool get saveFailed => _saveFailed;
  bool get hasUnsavedChanges => _dirtyJson != null;
  String? _dirtyJson;
  int _writeId = 0;
  List<Map<String, dynamic>> ledger = [];
  Future<void> _pending = Future.value();
  Future<void>? _restoreFuture;
  int get debt =>
      (day >= 2 && !food ? 200 : 0) + (day >= 6 && !repair ? 400 : 0);
  int get total => _money.fold(0, (a, b) => a + b);
  bool get goalMet => done && debt == 0 && _money[2] >= 150;
  String get hint => switch (day) {
    1 =>
      planned
          ? 'Đã chia tiền. Chạm lịch để qua ngày.'
          : 'Chạm ví trên bàn để chia 1 triệu đồng.',
    2 =>
      food
          ? 'Đã mua đủ thực phẩm.'
          : cart
          ? 'Mang giỏ đến quầy thu ngân.'
          : 'Đến cửa hàng, chạm kệ thực phẩm để lấy giỏ.',
    3 =>
      bought
          ? 'Tai nghe đã vào ba lô.'
          : liked
          ? 'Đã lưu tai nghe. Bạn có thể quay lại hôm nay.'
          : 'Cửa hàng vừa giảm giá tai nghe. Ghé xem nhé!',
    4 => met ? 'Buổi gặp đã kết thúc.' : 'Bạn cùng lớp đang chờ ở quán cà phê.',
    5 =>
      worked
          ? 'Đã nhận lương ca làm.'
          : job == 1
          ? 'Chạm máy pha để rót cà phê vào ly nhé.'
          : job == 2
          ? 'Cà phê đã rót xong. Chạm hộp sữa bên trái.'
          : job == 3
          ? 'Mang ly tới bàn An nhé.'
          : 'Quán cần người pha chế. Chạm vào ca làm tại quán.',
    6 =>
      repair
          ? 'Xe đã sửa xong.'
          : 'Xe hỏng! Mở điện thoại để xem hóa đơn sửa xe.',
    _ => 'Kiểm tra hóa đơn và khoản tiết kiệm trước khi chốt tuần.',
  };
  void _record(String text) {
    ledger.insert(0, {'day': day, 'text': text, 'money': List<int>.of(_money)});
  }

  void _enqueueWrite(String json) {
    final id = ++_writeId;
    _dirtyJson = json;
    _pending = _pending.then((_) async {
      try {
        await _store.write(json);
        if (id == _writeId) {
          _dirtyJson = null;
          _saveFailed = false;
          warning = null;
          if (!_disposed) notifyListeners();
        }
      } catch (_) {
        if (id == _writeId) {
          _saveFailed = true;
          warning = 'Chưa lưu được tiến độ trên thiết bị. Giữ ứng dụng mở để thử lại.';
          if (!_disposed) notifyListeners();
        }
      }
    });
  }

  void _changed() {
    _enqueueWrite(jsonEncode(toJson()));
    if (!_disposed) notifyListeners();
  }

  Future<bool> retrySave() async {
    if (_disposed) return false;
    final json = _dirtyJson;
    if (json == null) return !_saveFailed;
    _enqueueWrite(json);
    await _pending;
    return !_saveFailed && _dirtyJson == null;
  }

  Future<void> flush() => _pending;
  Future<void> restore() {
    if (_restoreFuture != null) return _restoreFuture!;
    final future = _runRestore();
    _restoreFuture = future;
    return future;
  }

  Future<void> _runRestore() async {
    _restoring = true;
    try {
      final raw = await _store.read();
      if (raw != null) {
        final d = jsonDecode(raw);
        if (d is! Map<String, dynamic> || d['version'] != 1) {
          throw const FormatException();
        }
        int integer(String k, int min, int max) {
          final v = d[k];
          if (v is! int || v < min || v > max) throw const FormatException();
          return v;
        }

        bool flag(String k) {
          final v = d[k];
          if (v is! bool) throw const FormatException();
          return v;
        }

        final balances = d['money'];
        if (balances is! List ||
            balances.length != 3 ||
            balances.any((n) => n is! int || n < 0 || n > 1150) ||
            balances.cast<int>().fold(0, (a, b) => a + b) > 1150) {
          throw const FormatException();
        }
        // Validate everything before applying any field, so corrupt snapshots are atomic.
        final nd = integer('day', 1, 7),
            ne = integer('energy', 0, 100),
            nh = integer('happiness', 0, 100),
            nr = integer('room', 0, 2),
            nj = integer('job', 0, 3),
            nrest = integer('restedDay', 0, 7);
        const flags = [
          'planned',
          'food',
          'repair',
          'bought',
          'met',
          'worked',
          'liked',
          'cart',
          'done',
        ];
        final booleans = {for (final k in flags) k: flag(k)};
        if (d['gender'] != 'Nam' && d['gender'] != 'Nữ') {
          throw const FormatException();
        }
        final log = d['ledger'];
        if (log is! List ||
            log.any(
              (e) =>
                  e is! Map ||
                  e['day'] is! int ||
                  e['day'] < 1 ||
                  e['day'] > 7 ||
                  e['text'] is! String ||
                  e['money'] is! List ||
                  (e['money'] as List).length != 3 ||
                  (e['money'] as List).any(
                    (n) => n is! int || n < 0 || n > 1150,
                  ),
            )) {
          throw const FormatException();
        }
        if (nj > 0 && (nd != 5 || nr != 2 || booleans['worked'] == true) ||
            booleans['done'] == true && nd != 7) {
          throw const FormatException();
        }
        final expectedTotal =
            1000 +
            (booleans['worked']! ? 150 : 0) -
            (booleans['food']! ? 200 : 0) -
            (booleans['repair']! ? 400 : 0) -
            (booleans['bought']! ? 450 : 0) -
            (booleans['met']! ? 250 : 0);
        if (balances.cast<int>().fold(0, (a, b) => a + b) != expectedTotal ||
            nrest > nd ||
            (nd > 1 && !booleans['planned']!) ||
            (booleans['food']! && nd < 2) ||
            (booleans['bought']! && nd < 3) ||
            (booleans['met']! && nd < 4) ||
            (booleans['worked']! && nd < 5) ||
            (booleans['repair']! && nd < 6)) {
          throw const FormatException();
        }
        day = nd;
        energy = ne;
        happiness = nh;
        room = nr;
        job = nj;
        restedDay = nrest;
        _money = balances.cast<int>().toList();
        planned = booleans['planned']!;
        food = booleans['food']!;
        repair = booleans['repair']!;
        bought = booleans['bought']!;
        met = booleans['met']!;
        worked = booleans['worked']!;
        liked = booleans['liked']!;
        cart = booleans['cart']!;
        done = booleans['done']!;
        gender = d['gender'];
        ledger = log.map((e) => Map<String, dynamic>.from(e)).toList();
      }
    } catch (_) {
      warning =
          'Chưa đọc được tiến độ đã lưu. Bắt đầu lượt mới trên thiết bị này.';
    } finally {
      _restoring = false;
      _restoreFuture = null;
      ready = true;
      if (!_disposed) notifyListeners();
    }
  }

  Map<String, dynamic> toJson() => {
    'version': 1,
    'day': day,
    'money': _money,
    'energy': energy,
    'happiness': happiness,
    'room': room,
    'job': job,
    'restedDay': restedDay,
    'planned': planned,
    'food': food,
    'repair': repair,
    'bought': bought,
    'met': met,
    'worked': worked,
    'liked': liked,
    'cart': cart,
    'done': done,
    'gender': gender,
    'ledger': ledger,
  };
  bool split(int reserve, int savings) {
    if (_restoring ||
        done ||
        planned ||
        reserve < 0 ||
        savings < 0 ||
        reserve + savings > 1000) {
      return false;
    }
    _money = [1000 - reserve - savings, reserve, savings];
    planned = true;
    _record('Chia tiền đầu tuần');
    _changed();
    return true;
  }

  bool transfer(int from, int to, int amount) {
    if (_restoring ||
        done ||
        !planned ||
        from < 0 ||
        from > 2 ||
        to < 0 ||
        to > 2 ||
        from == to ||
        amount < 1 ||
        amount > _money[from]) {
      return false;
    }
    _money[from] -= amount;
    _money[to] += amount;
    _record(
      '${['Chi dùng', 'Dự phòng', 'Tiết kiệm'][from]} → ${['Chi dùng', 'Dự phòng', 'Tiết kiệm'][to]} · ${hiveCash(amount)}',
    );
    _changed();
    return true;
  }

  bool pay(HiveExpense expense) {
    final paid = switch (expense) {
      HiveExpense.food => food,
      HiveExpense.repair => repair,
      HiveExpense.headphones => bought,
      HiveExpense.friend => met,
    };
    if (_restoring ||
        done ||
        !planned ||
        paid ||
        day < expense.firstDay ||
        ((expense == HiveExpense.headphones || expense == HiveExpense.friend) &&
            day != expense.firstDay) ||
        _money[0] < expense.cost ||
        expense == HiveExpense.friend && energy < 10) {
      return false;
    }
    _money[0] -= expense.cost;
    switch (expense) {
      case HiveExpense.food:
        food = true;
        cart = false;
      case HiveExpense.repair:
        repair = true;
      case HiveExpense.headphones:
        bought = true;
        happiness = (happiness + 15).clamp(0, 100);
      case HiveExpense.friend:
        met = true;
        energy -= 10;
        happiness = (happiness + 20).clamp(0, 100);
    }
    _record('${expense.title} −${hiveCash(expense.cost)}');
    _changed();
    return true;
  }

  bool rest() {
    if (_restoring || done || job > 0 || restedDay == day) return false;
    restedDay = day;
    energy = (energy + 10).clamp(0, 100);
    _changed();
    return true;
  }

  bool setRoom(int value) {
    if (_restoring || done || job > 0 && value != 2 || value < 0 || value > 2) {
      return false;
    }
    room = value;
    _changed();
    return true;
  }

  void chooseGender(String value) {
    if (_restoring || job > 0 || (value != 'Nam' && value != 'Nữ')) return;
    gender = value;
    _changed();
  }

  bool nextDay() {
    if (_restoring || done || !planned || job > 0) return false;
    if (day == 7) {
      done = true;
    } else {
      day++;
      room = 0;
      energy = (energy + 10).clamp(0, 100);
    }
    _changed();
    return true;
  }

  bool takeBasket() {
    if (_restoring || done || day < 2 || food) return false;
    cart = true;
    _changed();
    return true;
  }

  void toggleLike() {
    if (!_restoring && day == 3 && !bought && !done) {
      liked = !liked;
      _changed();
    }
  }

  bool startShift() {
    if (_restoring || day != 5 || worked || energy < 25 || job > 0 || done) {
      return false;
    }
    room = 2;
    job = 1;
    _changed();
    return true;
  }

  bool pourCoffee() {
    if (_restoring || job != 1) return false;
    job = 2;
    _changed();
    return true;
  }

  bool addMilk() {
    if (_restoring || job != 2) return false;
    job = 3;
    _changed();
    return true;
  }

  bool serveCoffee() {
    if (_restoring || job != 3 || worked || day != 5 || done) return false;
    worked = true;
    job = 0;
    _money[0] += 150;
    energy -= 25;
    _record('Lương ca làm +150.000 ₫');
    _changed();
    return true;
  }

  void reset() {
    if (_restoring) return;
    day = 1;
    _money = [550, 300, 150];
    energy = 80;
    happiness = 70;
    room = 0;
    job = 0;
    restedDay = 0;
    planned = food = repair = bought = met = worked = liked = cart = done =
        false;
    ledger = [];
    _changed();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
