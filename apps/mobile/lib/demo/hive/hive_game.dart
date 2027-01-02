import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../shell/design_system.dart';
import 'hive_controller.dart';
import 'hive_scene.dart';

class HiveGame extends StatefulWidget {
  const HiveGame({required this.controller, super.key});
  final HiveController controller;
  @override
  State<HiveGame> createState() => _HiveGameState();
}

class _HiveGameState extends State<HiveGame> {
  HiveController get c => widget.controller;
  bool overview = false, fullscreen = false, _sheetOpen = false;
  int _generation = 0;
  final amount = TextEditingController(text: '100');
  @override
  void initState() {
    super.initState();
    if (c.done) WidgetsBinding.instance.addPostFrameCallback((_) => result());
  }

  @override
  void dispose() {
    amount.dispose();
    if (fullscreen) {
      unawaited(SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge));
    }
    super.dispose();
  }

  void close() {
    if (_sheetOpen) {
      setState(() => _sheetOpen = false);
      Navigator.of(context).pop();
    }
  }

  void sheet(String title, Widget child) {
    if (!mounted) return;
    close();
    setState(() => _sheetOpen = true);
    final generation = ++_generation;
    showDialog<void>(
      context: context,
      barrierColor: const Color(0x6641250e),
      builder: (ctx) => Dialog(
        backgroundColor: FinzDesign.canvas,
        insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          title,
                          style: const TextStyle(fontSize: 21, height: 1.2),
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Đóng',
                      onPressed: () => Navigator.pop(ctx),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                child,
              ],
            ),
          ),
        ),
      ),
    ).whenComplete(() {
      if (mounted && generation == _generation) {
        setState(() => _sheetOpen = false);
      }
    });
  }

  Widget text(String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Text(
      value,
      style: const TextStyle(
        fontFamily: 'FinzRegular',
        fontSize: 15,
        height: 1.55,
        color: Color(0xff573d2c),
      ),
    ),
  );
  Widget button(String label, VoidCallback action, {bool secondary = false}) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: FinzButton(
          label: label,
          onPressed: action,
          colors: secondary
              ? const [Colors.white, Colors.white]
              : const [Color(0xffff9228), Color(0xffff7300)],
        ),
      );
  Widget amounts() => Column(
    children: [
      for (var i = 0; i < 3; i++)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(const ['Chi dùng', 'Dự phòng', 'Tiết kiệm'][i]),
              Text(hiveCash(c.money[i]), style: const TextStyle(fontSize: 18)),
            ],
          ),
        ),
    ],
  );
  void leave() {
    if (c.job > 0) {
      sheet('Quản lý', text('Giao ly cho An trước khi về nhé.'));
      return;
    }
    close();
    unawaited(c.flush());
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: c,
    builder: (context, _) => PopScope(
      canPop: c.job == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) sheet('Quản lý', text('Giao ly cho An trước khi về nhé.'));
      },
      child: Scaffold(
        body: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              colors: [Color(0xfff5bb75), Color(0xffffe2ae), Color(0xffffeecf)],
              radius: 1.1,
            ),
          ),
          child: SafeArea(
            child: Stack(
              children: [
                Positioned.fill(
                  child: HiveScene(
                    key: ValueKey(c.room),
                    controller: c,
                    onAction: interact,
                    overview: overview,
                    paused: _sheetOpen,
                  ),
                ),
                Positioned(
                  top: 10,
                  left: 6,
                  right: 6,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      hud('☰', 'Menu', menu),
                      hud(
                        '👛 ${c.planned ? '${c.money[0]}k' : '1tr'}',
                        'Ví chi dùng',
                        wallet,
                      ),
                      hud('⚡${c.energy} ❤️${c.happiness}', 'Chỉ số', menu),
                      hud(
                        '🌙 ${c.day}/7',
                        'Khép lại ngày',
                        end,
                        selected: true,
                      ),
                      hud(
                        '⛶',
                        'Toàn màn hình',
                        () => setState(() {
                          fullscreen = !fullscreen;
                          unawaited(
                            SystemChrome.setEnabledSystemUIMode(
                              fullscreen
                                  ? SystemUiMode.immersiveSticky
                                  : SystemUiMode.edgeToEdge,
                            ),
                          );
                        }),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  top: 61,
                  left: 10,
                  right: 10,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 13,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xed492b1d),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          c.hint,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      if (c.warning != null)
                        Container(
                          margin: const EdgeInsets.only(top: 6),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xee9b2c1a),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  c.warning!,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              if (c.saveFailed)
                                TextButton(
                                  onPressed: () => unawaited(c.retrySave()),
                                  style: TextButton.styleFrom(
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    minimumSize: Size.zero,
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  child: const Text('Thử lại'),
                                ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                Positioned(
                  bottom: 12,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: const Color(0xaa513120),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          hud(
                            '🏠',
                            'Phòng trọ',
                            () => place(0),
                            selected: c.room == 0,
                          ),
                          hud(
                            '🏪',
                            'Cửa hàng',
                            () => place(1),
                            selected: c.room == 1,
                          ),
                          hud(
                            '☕',
                            'Quán cà phê',
                            () => place(2),
                            selected: c.room == 2,
                          ),
                          const SizedBox(width: 5),
                          hud('📱', 'Tin và hóa đơn', phone),
                          hud('📒', 'Sổ thu chi', book),
                          hud('🎒', 'Ba lô', bag),
                          hud(
                            overview ? '🔎' : '🔍',
                            'Đổi góc nhìn',
                            () => setState(() => overview = !overview),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
  Widget hud(
    String emoji,
    String label,
    VoidCallback action, {
    bool selected = false,
  }) => Flexible(
    flex: 1,
    fit: FlexFit.loose,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Tooltip(
        message: label,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: selected ? const Color(0xffffbd36) : FinzDesign.canvas,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: selected
                    ? const Color(0xffdf6a0a)
                    : const Color(0xffc98445),
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: TextButton(
            onPressed: action,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 6),
              minimumSize: const Size(36, 38),
              foregroundColor: FinzDesign.ink,
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                emoji,
                style: TextStyle(fontSize: emoji.length > 8 ? 13 : 17),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  void menu() => sheet(
    'Tổ Ong · Ngày ${c.day}/7',
    Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        text(
          'Chạm sàn để đi, chạm biểu tượng trên đồ vật để tương tác. Dùng kính lúp để đổi góc nhìn.',
        ),
        amounts(),
        text('⚡ ${c.energy} năng lượng　❤️ ${c.happiness} hài lòng'),
        button('Sổ thu chi', book),
        button('Ba lô', bag, secondary: true),
        text('Nhân vật'),
        Wrap(
          spacing: 8,
          children: [
            for (final g in ['Nam', 'Nữ'])
              ChoiceChip(
                label: Text(g),
                selected: c.gender == g,
                onSelected: (_) {
                  c.chooseGender(g);
                  close();
                },
              ),
          ],
        ),
        button('Về Tổ Ong', leave),
      ],
    ),
  );
  void place(int room) {
    if (c.done) return result();
    if (!c.setRoom(room)) {
      sheet('Quản lý', text('Giao ly cho An trước khi rời ca nhé.'));
      return;
    }
    close();
  }

  void wallet() {
    if (!c.planned) {
      var reserve = 300, savings = 150;
      sheet(
        'Chia tiền cho 7 ngày',
        StatefulBuilder(
          builder: (context, update) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              text(
                'Gia đình vừa gửi 1.000.000 ₫. Hãy giữ lại ít nhất 150.000 ₫ đến cuối tuần và trả đủ hóa đơn.',
              ),
              text('Chi dùng　${hiveCash(1000 - reserve - savings)}'),
              Text('Dự phòng　${hiveCash(reserve)}'),
              Slider(
                label: hiveCash(reserve),
                value: reserve.toDouble(),
                min: 0,
                max: 1000,
                divisions: 100,
                onChanged: (v) => update(() {
                  reserve = v.round();
                  if (reserve + savings > 1000) savings = 1000 - reserve;
                }),
              ),
              Text('Tiết kiệm　${hiveCash(savings)}'),
              Slider(
                label: hiveCash(savings),
                value: savings.toDouble(),
                min: 0,
                max: 1000,
                divisions: 100,
                onChanged: (v) => update(() {
                  savings = v.round();
                  if (reserve + savings > 1000) reserve = 1000 - savings;
                }),
              ),
              button('Xác nhận kế hoạch', () {
                c.split(reserve, savings);
                close();
              }),
            ],
          ),
        ),
      );
      return;
    }
    var from = 1, to = 0;
    String? error;
    sheet(
      'Ví ba túi',
      StatefulBuilder(
        builder: (context, update) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            amounts(),
            if (!c.done) ...[
              text('Chuyển từ'),
              DropdownButtonFormField<int>(
                key: const Key('wallet-from'),
                initialValue: from,
                items: [
                  for (var i = 0; i < 3; i++)
                    DropdownMenuItem(
                      value: i,
                      child: Text(
                        const ['Chi dùng', 'Dự phòng', 'Tiết kiệm'][i],
                      ),
                    ),
                ],
                onChanged: (v) => from = v!,
              ),
              text('Đến'),
              DropdownButtonFormField<int>(
                key: const Key('wallet-to'),
                initialValue: to,
                items: [
                  for (var i = 0; i < 3; i++)
                    DropdownMenuItem(
                      value: i,
                      child: Text(
                        const ['Chi dùng', 'Dự phòng', 'Tiết kiệm'][i],
                      ),
                    ),
                ],
                onChanged: (v) => to = v!,
              ),
              text('Số tiền (nghìn đồng)'),
              TextField(
                key: const Key('wallet-amount'),
                controller: amount,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(hintText: '100'),
              ),
              if (error != null) text(error!),
              button('Chuyển tiền', () {
                final n = int.tryParse(amount.text.trim());
                if (n == null || !c.transfer(from, to, n)) {
                  update(
                    () => error = 'Chọn hai túi khác nhau và nhập số nguyên dương trong số dư.',
                  );
                } else {
                  sheet(
                    'Đã chuyển ${hiveCash(n)}',
                    Column(
                      children: [
                        amounts(),
                        button('Xem hóa đơn', phone),
                        button('Mở ví', wallet, secondary: true),
                      ],
                    ),
                  );
                }
              }),
              button('Hóa đơn · ${hiveCash(c.debt)}', phone, secondary: true),
            ],
          ],
        ),
      ),
    );
  }

  void end() {
    if (c.job > 0) {
      sheet('Quản lý', text('Giao ly cho An trước khi hết ngày nhé.'));
      return;
    }
    if (c.done) return result();
    if (!c.planned) return wallet();
    sheet(
      'Ngày ${c.day} · Nhìn lại',
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          amounts(),
          text('Hóa đơn chưa trả · ${hiveCash(c.debt)}'),
          if (c.debt > 0) ...[
            text(
              c.day == 7
                  ? 'Nếu chốt bây giờ, bạn chưa đạt mục tiêu.'
                  : 'Khoản chưa trả sẽ chuyển sang ngày mai.',
            ),
            button('Xem hóa đơn', phone, secondary: true),
          ],
          button(c.day == 7 ? 'Chốt tuần' : 'Ngủ đến ngày ${c.day + 1}', () {
            c.nextDay();
            close();
            if (c.done) result();
          }),
        ],
      ),
    );
  }

  void bill(HiveExpense expense) {
    final left = c.money[0] - expense.cost;
    sheet(
      expense.title,
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          text('Chi từ túi chi dùng　${hiveCash(expense.cost)}'),
          text('Số dư hiện tại · ${hiveCash(c.money[0])}'),
          if (left < 0) ...[
            text(
              'Thiếu ${hiveCash(-left)}. Bạn có thể chuyển tiền từ túi khác.',
            ),
            button('Mở ví', wallet),
          ] else ...[
            text('Còn lại sau khi trả · ${hiveCash(left)}'),
            button('Thanh toán ${hiveCash(expense.cost)}', () {
              if (c.pay(expense)) {
                sheet(
                  'Đã thanh toán',
                  Column(
                    children: [
                      text('${expense.title} · −${hiveCash(expense.cost)}'),
                      text('Chi dùng còn ${hiveCash(c.money[0])}'),
                      button('Xem sổ', book, secondary: true),
                    ],
                  ),
                );
              } else {
                sheet(
                  'Chưa thể thanh toán',
                  text(
                    expense == HiveExpense.friend && c.energy < 10
                        ? 'Bạn cần 10 năng lượng.'
                        : 'Kiểm tra số dư và điều kiện giao dịch.',
                  ),
                );
              }
            }),
          ],
        ],
      ),
    );
  }

  void phone() => sheet(
    'Điện thoại',
    Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        text('Hóa đơn đang chờ · ${hiveCash(c.debt)}'),
        if (!c.done && c.day >= 2 && !c.food)
          button('Thực phẩm · 200.000 ₫', () => bill(HiveExpense.food)),
        if (!c.done && c.day >= 6 && !c.repair)
          button('Xưởng xe · 400.000 ₫', () => bill(HiveExpense.repair)),
        text(
          const [
            '',
            'Mẹ • Mẹ gửi con một triệu cho tuần này nhé!',
            'Cửa hàng • Giỏ đồ ăn tuần này đã có hàng.',
            'Cửa hàng • Tai nghe giảm còn 450.000 ₫ hôm nay.',
            'An • Mình đang ở quán, ghé chơi nhé!',
            'Quản lý • Em nhận ca hôm nay được không?',
            'Xưởng xe • Xe cần sửa, tổng cộng 400.000 ₫.',
            'Mẹ • Tuần đầu tự lập thế nào rồi con?',
          ][c.day],
        ),
        button('Mở ví', wallet, secondary: true),
      ],
    ),
  );
  void book() => sheet(
    'Sổ thu chi',
    Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        amounts(),
        text('Tổng ba túi · ${hiveCash(c.total)}'),
        for (final e in c.ledger) ...[
          const Divider(color: Color(0xffead9bc)),
          Text('Ngày ${e['day']} · ${e['text']}'),
          text('Chi dùng còn ${hiveCash((e['money'] as List)[0] as int)}'),
        ],
      ],
    ),
  );
  void bag() => sheet(
    'Ba lô của Ong',
    text(
      [
            if (c.food) 'Thực phẩm cả tuần',
            if (c.bought) 'Tai nghe' else if (c.liked) '♡ Đã lưu tai nghe',
            if (c.repair) 'Xe đã sửa',
          ].isEmpty
          ? 'Chưa có vật phẩm.'
          : [
              if (c.food) 'Thực phẩm cả tuần',
              if (c.bought) 'Tai nghe' else if (c.liked) '♡ Đã lưu tai nghe',
              if (c.repair) 'Xe đã sửa',
            ].join(' · '),
    ),
  );
  void result() => sheet(
    c.goalMet ? 'Đã đạt mục tiêu!' : 'Tuần đầu tự lập',
    Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: FinzArt(
            c.goalMet ? 'asset_07.png' : 'asset_03.png',
            size: 105,
          ),
        ),
        amounts(),
        text('Hóa đơn chưa trả · ${hiveCash(c.debt)}'),
        text(
          '${c.bought
              ? 'Tai nghe đã lấy 450.000 ₫ từ tiền chi dùng. '
              : c.liked
              ? 'Bạn đã lưu tai nghe và giữ lại 450.000 ₫. '
              : ''}${c.worked ? 'Ca làm thêm mang về 150.000 ₫. ' : ''}Sau khi trừ hóa đơn và mục tiêu 150.000 ₫, tổng tiền ${c.total - c.debt >= 150 ? 'dư' : 'thiếu'} ${hiveCash((c.total - c.debt - 150).abs())}.',
        ),
        button('Xem sổ', book, secondary: true),
        button('Chơi lại từ ngày 1', () {
          c.reset();
          close();
        }),
        button('Về Home', leave, secondary: true),
      ],
    ),
  );
  void interact(String key) {
    if (c.done) return result();
    switch (key) {
      case 'wallet':
        wallet();
      case 'phone':
        phone();
      case 'end':
        end();
      case 'rest':
        final rested = c.rest();
        sheet(
          rested ? 'Nghỉ một lát' : 'Giường ngủ',
          text(
            rested
                ? 'Năng lượng hiện tại · ${c.energy}/100'
                : 'Bạn đã nghỉ hôm nay.',
          ),
        );
      case 'basket':
        if (!c.takeBasket()) {
          sheet(
            'Kệ thực phẩm',
            text(
              c.food ? 'Bạn đã mua đủ đồ ăn.' : 'Hàng mới sẽ về vào ngày 2.',
            ),
          );
        } else {
          sheet(
            'Giỏ thực phẩm',
            Column(
              children: [
                text('Gạo, rau, trứng và sữa　200.000 ₫'),
                text('Giỏ đã sẵn sàng. Chạm quầy thu ngân để thanh toán.'),
                button('Mang giỏ ra quầy', () => bill(HiveExpense.food)),
              ],
            ),
          );
        }
      case 'checkout':
        if (c.cart && !c.food) {
          bill(HiveExpense.food);
        } else {
          sheet('Quầy thu ngân', text('Giỏ hàng trống.'));
        }
      case 'phones':
        headphones();
      case 'friend':
        friend();
      case 'work':
        work();
      case 'milk':
        if (c.addMilk()) {
          sheet(
            'Bạn',
            Column(
              children: [
                text('Cà phê sữa xong rồi! Mình mang tới bàn An.'),
                button('Mang ly tới An', friend),
              ],
            ),
          );
        } else {
          sheet(
            'Quản lý',
            text(
              c.job == 3 ? 'Mang ly cho An nhé.' : 'Bắt đầu từ máy pha nhé.',
            ),
          );
        }
    }
  }

  void headphones() => sheet(
    'Tai nghe',
    Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (c.bought)
          text('Đã có trong ba lô.')
        else if (c.day != 3)
          text('Ưu đãi chỉ mở vào ngày 3.')
        else ...[
          text('Giá hôm nay　450.000 ₫\nHài lòng +15'),
          button(
            'Đeo thử',
            () => sheet(
              'Bạn',
              Column(
                children: [
                  text('Đeo vừa quá! Sau khi mua mình còn bao nhiêu?'),
                  button('Mua · 450.000 ₫', () => bill(HiveExpense.headphones)),
                  button('Để lại', close, secondary: true),
                ],
              ),
            ),
          ),
          button('Xem thanh toán', () => bill(HiveExpense.headphones)),
          button(c.liked ? '♥ Đã lưu' : '♡ Lưu yêu thích', () {
            c.toggleLike();
            headphones();
          }, secondary: true),
          button('Xem ví', wallet, secondary: true),
        ],
      ],
    ),
  );
  void friend() {
    if (c.job == 3 && c.serveCoffee()) {
      sheet(
        'An',
        Column(
          children: [
            text('Cảm ơn cậu! Quản lý chuyển 150.000 ₫ tiền ca rồi đấy.'),
            button('Kiểm tra sổ', book),
          ],
        ),
      );
      return;
    }
    sheet(
      'An · Bạn cùng lớp',
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          text(
            c.job > 0
                ? 'Mình chờ cà phê sữa nhé!'
                : 'Chào cậu! Tuần đầu ở trọ thế nào rồi?',
          ),
          if (c.job == 0) ...[
            button(
              'Trò chuyện',
              () => sheet(
                'An',
                Column(
                  children: [
                    text('Ừ, mình ngồi nói chuyện thôi. Ở trọ quen chưa?'),
                    button(
                      'Kể chuyện ở trọ',
                      () => sheet(
                        'Bạn',
                        Column(
                          children: [
                            text(
                              c.food
                                  ? 'Mình vừa mua đồ nấu đủ cả tuần!'
                                  : 'Mình đang tính tiền ăn tuần này.',
                            ),
                            button(
                              'Nghe An chia sẻ',
                              () => sheet(
                                'An',
                                text(
                                  'Mình hay lên thực đơn rồi mới đi chợ. Đỡ mua dư lắm.',
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              secondary: true,
            ),
            if (c.day == 4 && !c.met) ...[
              text('Buổi gặp · −10 năng lượng, +20 hài lòng'),
              button('Xem hóa đơn 250.000 ₫', () => bill(HiveExpense.friend)),
            ],
          ],
        ],
      ),
    );
  }

  void work() {
    if (c.worked || c.day != 5 || c.energy < 25) {
      sheet(
        'Quầy pha chế',
        text(
          c.worked
              ? 'Bạn đã nhận lương.'
              : 'Ca làm mở ngày 5 và cần 25 năng lượng.',
        ),
      );
      return;
    }
    if (c.job == 1) {
      c.pourCoffee();
      sheet(
        'Quản lý',
        Column(
          children: [
            text('Cà phê đã rót xong. Chạm hộp sữa bên trái.'),
            button('Thêm sữa', () => interact('milk')),
          ],
        ),
      );
      return;
    }
    if (c.job > 1) {
      sheet(
        'Quản lý',
        text(
          c.job == 2 ? 'Thêm sữa vào ly nữa nhé.' : 'Mang ly tới bàn An nhé.',
        ),
      );
      return;
    }
    sheet(
      'Ca pha chế',
      Column(
        children: [
          text(
            'Hoàn thành một ly cà phê sữa để nhận 150.000 ₫. Ca này cần 25 năng lượng.',
          ),
          button('Nhận ca', () {
            c.startShift();
            sheet(
              'Quản lý',
              Column(
                children: [
                  text('Chạm máy pha để rót cà phê vào ly nhé.'),
                  button('Rót cà phê', work),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
