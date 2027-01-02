import 'dart:async';

import 'package:finz_mobile/demo/spending/spending_controller.dart';
import 'package:finz_mobile/demo/spending/receipt_picker.dart';
import 'package:flutter_test/flutter_test.dart';

class PendingPicker implements ReceiptPicker {
  int calls = 0;
  Completer<ReceiptImage?> next = Completer<ReceiptImage?>();
  @override
  Future<ReceiptImage?> pick() {
    calls++;
    return next.future;
  }
}

void main() {
  test('minor and missing consent never open image picker', () async {
    final picker = PendingPicker(),
        minor = SpendingController(
          picker: PendingPicker(),
          imageAllowed: false,
        );
    expect(minor.setAfter(true), false);
    expect(minor.after, false);
    expect(minor.message, contains('18 tuổi'));
    final c = SpendingController(picker: picker);
    await c.chooseImage();
    c.setAfter(true);
    await c.chooseImage();
    expect(picker.calls, 0);
    c.setConsent(true);
    final work = c.chooseImage();
    expect(picker.calls, 1);
    expect(c.picking, true);
    picker.next.complete(
      const ReceiptImage(name: 'receipt.png', path: '/local/receipt.png'),
    );
    await work;
    expect(c.image!.name, 'receipt.png');
    expect(c.submit(link: '', budget: '500.000', price: '250.000'), true);
    expect(c.result!.message, 'Sau giao dịch, bạn còn 250.000đ.');
    c.setConsent(false);
    expect(c.image, isNull);
    expect(c.result, isNull);
    c.dispose();
    minor.dispose();
  });
  test(
    'reset or mode change discards late picker result and reset preserves mode',
    () async {
      final picker = PendingPicker(),
          c = SpendingController(picker: PendingPicker());
      final active = SpendingController(picker: picker);
      active.setAfter(true);
      active.setConsent(true);
      final pending = active.chooseImage();
      active.reset();
      picker.next.complete(
        const ReceiptImage(name: 'late.png', path: '/local/late.png'),
      );
      await pending;
      expect(active.after, true);
      expect(active.consent, false);
      expect(active.image, isNull);
      expect(active.picking, false);
      picker.next = Completer<ReceiptImage?>();
      active.setConsent(true);
      final later = active.chooseImage();
      active.setAfter(false);
      picker.next.complete(
        const ReceiptImage(name: 'late2.png', path: '/local/late2.png'),
      );
      await later;
      expect(active.image, isNull);
      expect(active.after, false);
      active.dispose();
      c.dispose();
    },
  );
  test(
    'picker cancel preserves selection and safe error permits retry',
    () async {
      final p = PendingPicker(),
          c = SpendingController(picker: PendingPicker());
      final active = SpendingController(picker: p);
      active.setAfter(true);
      active.setConsent(true);
      var pending = active.chooseImage();
      p.next.complete(
        const ReceiptImage(name: 'one.png', path: '/local/one.png'),
      );
      await pending;
      p.next = Completer<ReceiptImage?>();
      pending = active.chooseImage();
      p.next.complete(null);
      await pending;
      expect(active.image!.name, 'one.png');
      expect(
        active.submit(link: '', budget: '500.000', price: '100.000'),
        true,
      );
      expect(active.result, isNotNull);
      p.next = Completer<ReceiptImage?>();
      pending = active.chooseImage();
      p.next.completeError(StateError('private local path'));
      await pending;
      expect(active.picking, false);
      expect(active.result, isNull);
      expect(active.message, contains('Vui lòng thử lại'));
      expect(active.message, isNot(contains('private')));
      active.dispose();
      c.dispose();
    },
  );
  test('dispose during pick does not notify or revive selected file', () async {
    final p = PendingPicker(), c = SpendingController(picker: PendingPicker());
    final active = SpendingController(picker: p);
    active.setAfter(true);
    active.setConsent(true);
    var events = 0;
    active.addListener(() => events++);
    final pending = active.chooseImage();
    final before = events;
    active.dispose();
    p.next.complete(
      const ReceiptImage(name: 'late.png', path: '/local/late.png'),
    );
    await pending;
    expect(events, before);
    expect(active.image, isNull);
    c.dispose();
  });
}
