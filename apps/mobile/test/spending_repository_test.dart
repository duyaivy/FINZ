import 'package:finz_mobile/demo/spending/spending_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const repo = MockSpendingRepository();
  SpendingDraft before(
    String b,
    String p, {
    String link = 'https://example.com/tai-nghe',
  }) => SpendingDraft(link: link, budget: b, price: p);
  test('sample and equal/under budget preserve prototype copy and colors', () {
    final sample = repo.check(before('500.000', '650.000'));
    expect(
      sample.message,
      'Mua món này sẽ vượt 150.000đ so với ngân sách. Bạn có thể lưu lại và cân nhắc sau.',
    );
    expect(sample.caution, true);
    expect(
      repo.check(before('500000', '450000')).message,
      'Nếu mua, bạn còn 50.000đ.',
    );
    expect(repo.check(before('500000', '450000')).caution, false);
    final equal = repo.check(before('500000', '500000'));
    expect(equal.message, 'Nếu mua, bạn còn 0đ.');
    expect(equal.caution, true);
  });
  test('money pattern, zero and unsafe integers match JS validation', () {
    for (final raw in [
      '-1',
      '50.5',
      '1,000',
      '1.00',
      'a',
      '1e3',
      ' 100 ',
      '9.007.199.254.740.992',
    ]) {
      expect(MockSpendingRepository.parseMoney(raw), isNull, reason: raw);
    }
    expect(
      MockSpendingRepository.parseMoney('9.007.199.254.740.991'),
      9007199254740991,
    );
    expect(MockSpendingRepository.parseMoney('1000.000'), 1000000);
    expect(repo.validate(before('0', '1')), isEmpty);
    expect(repo.validate(before('0', '0'))['price'], isNotNull);
  });
  test('URL is required before buying; after requires consent and selected local image', () {
    for (final url in ['', 'ftp://example.com', 'example.com', 'https://']) {
      expect(repo.validate(before('500', '100', link: url))['link'], isNotNull);
    }
    expect(
      repo.validate(before('500', '100', link: 'http://example.com')),
      isEmpty,
    );
    const after = SpendingDraft(
      link: '',
      budget: '500.000',
      price: '650.000',
      after: true,
      consent: true,
      hasImage: true,
    );
    expect(repo.validate(after), isEmpty);
    expect(
      repo.check(after).message,
      'Đã vượt 150.000đ so với ngân sách. Hãy rà lại các khoản chưa cần chi.',
    );
    expect(
      repo.validate(
        const SpendingDraft(link: '', budget: '500', price: '100', after: true),
      )['consent'],
      isNotNull,
    );
    expect(
      repo.validate(
        const SpendingDraft(
          link: '',
          budget: '500',
          price: '100',
          after: true,
          consent: true,
        ),
      )['image'],
      isNotNull,
    );
  });
}
