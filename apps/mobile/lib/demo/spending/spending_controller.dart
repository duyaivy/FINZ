import 'package:flutter/foundation.dart';

import 'receipt_picker.dart';
import 'spending_repository.dart';

class SpendingController extends ChangeNotifier {
  SpendingController({
    required this.picker,
    this.imageAllowed = true,
    this.repository = const MockSpendingRepository(),
  });
  final ReceiptPicker picker;
  final bool imageAllowed;
  final SpendingRepository repository;
  bool _after = false, _consent = false, _picking = false, _disposed = false;
  int _generation = 0;
  ReceiptImage? _image;
  SpendingResult? _result;
  String? _message;
  Map<String, String> _errors = {};
  bool get after => _after;
  bool get consent => _consent;
  bool get picking => _picking;
  ReceiptImage? get image => _image;
  SpendingResult? get result => _result;
  String? get message => _message;
  Map<String, String> get errors => Map.unmodifiable(_errors);
  void _notify() {
    if (!_disposed) notifyListeners();
  }

  void touch() {
    _result = null;
    _message = null;
    _errors = {};
    _notify();
  }

  void reset() {
    _generation++;
    _picking = false;
    _consent = false;
    _image = null;
    touch();
  }

  bool setAfter(bool value) {
    if (value && !imageAllowed) {
      _result = null;
      _message = 'Tính năng ảnh giao dịch dành cho người từ 18 tuổi.';
      _notify();
      return false;
    }
    _after = value;
    reset();
    return true;
  }

  void setConsent(bool value) {
    _generation++;
    _picking = false;
    _consent = value;
    _image = null;
    touch();
  }

  Future<void> chooseImage() async {
    if (!_after || !imageAllowed || !_consent || _picking || _disposed) return;
    final generation = ++_generation;
    _picking = true;
    _notify();
    try {
      final image = await picker.pick();
      if (_disposed || generation != _generation || !_after || !_consent) {
        return;
      }
      if (image != null) {
        _image = image;
        touch();
      }
    } catch (_) {
      if (!_disposed && generation == _generation) {
        _result = null;
        _message = 'Chưa mở được thư viện ảnh. Vui lòng thử lại.';
        _notify();
      }
    } finally {
      if (!_disposed && generation == _generation) {
        _picking = false;
        _notify();
      }
    }
  }

  bool submit({
    required String link,
    required String budget,
    required String price,
  }) {
    final draft = SpendingDraft(
      link: link,
      budget: budget,
      price: price,
      after: _after,
      consent: _consent,
      hasImage: _image != null,
    );
    _message = null;
    _result = null;
    _errors = repository.validate(draft);
    if (_errors.isNotEmpty) {
      _notify();
      return false;
    }
    _result = repository.check(draft);
    _notify();
    return true;
  }

  @override
  void dispose() {
    _disposed = true;
    _generation++;
    _image = null;
    super.dispose();
  }
}
