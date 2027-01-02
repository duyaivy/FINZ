/// Read-only prototype fixtures. An API adapter can implement this boundary later.
abstract interface class DemoRepository {
  String get displayName;
  bool get transactionImagesAllowed;
  List<DemoLesson> get lessons;
}

class DemoLesson {
  const DemoLesson(this.number, this.title, this.description, this.progress);
  final int number;
  final String title;
  final String description;
  final double progress;
  String get status => progress > 0 ? 'Đang học' : 'Chưa học';
  String get caption => progress > 0 ? '50% · Còn 3 phút' : '0% · Chưa bắt đầu';
  String get action => progress > 0 ? 'Tiếp tục học →' : 'Bắt đầu học →';
}

class MockDemoRepository implements DemoRepository {
  const MockDemoRepository({this.transactionImagesAllowed = true});
  @override
  final bool transactionImagesAllowed;
  @override
  String get displayName => 'Dung';
  @override
  List<DemoLesson> get lessons => const [
    DemoLesson(
      1,
      'Bạn đang kiểm soát tiền hay bị tiền kiểm soát?',
      'Bạn đã xem 50% video. Xem hết 3 phút còn lại để mở câu hỏi ôn tập.',
      .5,
    ),
    DemoLesson(
      2,
      'Bài 02',
      'Những yếu tố bên ngoài đang ảnh hưởng cách bạn tiêu tiền',
      0,
    ),
    DemoLesson(
      3,
      'Bài 03',
      'Vì sao thu nhập tăng nhưng bạn vẫn không dư tiền',
      0,
    ),
  ];
}
