class SpendingDraft {
  const SpendingDraft({
    required this.link,
    required this.budget,
    required this.price,
    this.after = false,
    this.consent = false,
    this.hasImage = false,
  });
  final String link, budget, price;
  final bool after, consent, hasImage;
}

class SpendingResult {
  const SpendingResult({
    required this.message,
    required this.caution,
    required this.remaining,
  });
  final String message;
  final bool caution;
  final int remaining;
}

abstract interface class SpendingRepository {
  Map<String, String> validate(SpendingDraft draft);
  SpendingResult check(SpendingDraft draft);
}

/// Arithmetic fixture only. Never fetches a URL, uploads an image or reads prices.
class MockSpendingRepository implements SpendingRepository {
  const MockSpendingRepository();
  static final _moneyPattern = RegExp(r'^[0-9]+([.][0-9]{3})*$');
  static int? parseMoney(String text) {
    if (!_moneyPattern.hasMatch(text)) return null;
    final n = BigInt.tryParse(text.replaceAll('.', ''));
    if (n == null || n > BigInt.from(9007199254740991)) return null;
    return n.toInt();
  }

  @override
  Map<String, String> validate(SpendingDraft draft) {
    final errors = <String, String>{};
    if (!draft.after) {
      final uri = Uri.tryParse(draft.link.trim());
      if (uri == null ||
          !['http', 'https'].contains(uri.scheme) ||
          !uri.hasAuthority ||
          uri.host.isEmpty) {
        errors['link'] = 'Nhập link sản phẩm http:// hoặc https:// hợp lệ.';
      }
    } else {
      if (!draft.consent) {
        errors['consent'] =
            'Xác nhận bạn từ 18 tuổi và đồng ý dùng ảnh đã chọn.';
      }
      if (!draft.hasImage) {
        errors['image'] = 'Chọn một ảnh giao dịch từ thư viện.';
      }
    }
    if (parseMoney(draft.budget) == null) {
      errors['budget'] = 'Kiểm tra lại số tiền.';
    }
    final price = parseMoney(draft.price);
    if (price == null || price <= 0) errors['price'] = 'Kiểm tra lại số tiền.';
    return errors;
  }

  static String amount(int value) => value.toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => '.',
  );
  @override
  SpendingResult check(SpendingDraft draft) {
    if (validate(draft).isNotEmpty) {
      throw const FormatException('Invalid spending draft');
    }
    final remaining = parseMoney(draft.budget)! - parseMoney(draft.price)!,
        money = '${amount(remaining.abs())}đ';
    return SpendingResult(
      remaining: remaining,
      caution: remaining <= 0,
      message: remaining < 0
          ? '${draft.after ? 'Đã vượt ' : 'Mua món này sẽ vượt '}$money so với ngân sách. ${draft.after ? 'Hãy rà lại các khoản chưa cần chi.' : 'Bạn có thể lưu lại và cân nhắc sau.'}'
          : '${draft.after ? 'Sau giao dịch, bạn còn ' : 'Nếu mua, bạn còn '}$money.',
    );
  }
}
