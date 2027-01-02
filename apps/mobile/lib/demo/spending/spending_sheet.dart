import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../shell/design_system.dart';
import 'receipt_picker.dart';
import 'spending_controller.dart';

Future<void> showSpendingCheck(
  BuildContext context, {
  bool imageAllowed = true,
  ReceiptPicker? picker,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  backgroundColor: FinzDesign.canvas,
  barrierColor: const Color(0x6241270d),
  constraints: const BoxConstraints(maxWidth: 440),
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
  ),
  builder: (_) => SpendingSheet(
    imageAllowed: imageAllowed,
    picker: picker ?? NativeReceiptPicker(),
  ),
);

class SpendingSheet extends StatefulWidget {
  const SpendingSheet({
    required this.imageAllowed,
    required this.picker,
    super.key,
  });
  final bool imageAllowed;
  final ReceiptPicker picker;
  @override
  State<SpendingSheet> createState() => _SpendingSheetState();
}

class _SpendingSheetState extends State<SpendingSheet> {
  late final c = SpendingController(
    picker: widget.picker,
    imageAllowed: widget.imageAllowed,
  );
  final link = TextEditingController(),
      budget = TextEditingController(),
      price = TextEditingController();
  final scroll = ScrollController(), resultKey = GlobalKey();
  @override
  void dispose() {
    c.dispose();
    link.dispose();
    budget.dispose();
    price.dispose();
    scroll.dispose();
    super.dispose();
  }

  void clearFields() {
    FocusScope.of(context).unfocus();
    link.clear();
    budget.clear();
    price.clear();
    if (scroll.hasClients) scroll.jumpTo(0);
  }

  void reset() {
    c.reset();
    clearFields();
  }

  void mode(bool after) {
    if (c.setAfter(after)) clearFields();
  }

  void submit() {
    FocusScope.of(context).unfocus();
    c.submit(link: link.text, budget: budget.text, price: price.text);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && resultKey.currentContext != null) {
        Scrollable.ensureVisible(
          resultKey.currentContext!,
          alignment: 1,
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 180),
        );
      }
    });
  }

  void sample() {
    link.text = 'https://example.com/tai-nghe';
    budget.text = '500.000';
    price.text = '650.000';
    submit();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: c,
    builder: (context, _) {
      final keyboard = MediaQuery.viewInsetsOf(context).bottom;
      return Padding(
        padding: EdgeInsets.only(bottom: keyboard),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: math.max(
              140,
              MediaQuery.sizeOf(context).height * .91 - keyboard,
            ),
          ),
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              controller: scroll,
              padding: const EdgeInsets.fromLTRB(18, 20, 18, 26),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Kiểm tra chi tiêu',
                          style: TextStyle(fontSize: 22),
                        ),
                      ),
                      SizedBox(
                        width: 32,
                        height: 32,
                        child: IconButton(
                          tooltip: 'Đóng',
                          onPressed: () => Navigator.pop(context),
                          padding: EdgeInsets.zero,
                          style: IconButton.styleFrom(
                            backgroundColor: const Color(0xfffaebd4),
                          ),
                          icon: const Icon(Icons.close, size: 20),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: modeButton(
                          false,
                          'TRƯỚC KHI MUA',
                          '🔗 Link mua hàng',
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: modeButton(
                          true,
                          'SAU KHI CHI',
                          '🖼️ Ảnh giao dịch',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (!c.after) ...[
                    field(
                      'Link sản phẩm',
                      link,
                      'Dán link sản phẩm tại đây',
                      'spending-link',
                      c.errors['link'],
                      url: true,
                    ),
                    explanation(
                      'Bản thử nghiệm dùng giá bạn xác nhận, chưa tự đọc giá từ link.',
                    ),
                  ] else ...[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 28,
                          height: 28,
                          child: Checkbox(
                            key: const Key('spending-consent'),
                            semanticLabel:
                                'Tôi từ 18 tuổi và đồng ý dùng ảnh đã chọn.',
                            value: c.consent,
                            onChanged: (v) => c.setConsent(v ?? false),
                            activeColor: const Color(0xffed790a),
                          ),
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: GestureDetector(
                            excludeFromSemantics: true,
                            onTap: () => c.setConsent(!c.consent),
                            child: const ExcludeSemantics(
                              child: Text(
                                'Tôi từ 18 tuổi và đồng ý dùng ảnh đã chọn.',
                                style: TextStyle(fontSize: 14),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (c.errors['consent'] != null)
                      error(c.errors['consent']!),
                    explanation(
                      'Chọn một ảnh giao dịch từ thư viện. Bản mẫu chưa tự nhận diện số tiền. Ảnh không được tải lên máy chủ.',
                    ),
                    Row(
                      children: [
                        OutlinedButton(
                          key: const Key('spending-pick'),
                          onPressed: c.consent && !c.picking
                              ? c.chooseImage
                              : null,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: FinzDesign.ink,
                            backgroundColor: Colors.white,
                            side: const BorderSide(color: Color(0xffebd9c3)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(13),
                            ),
                          ),
                          child: Text(c.picking ? 'Đang chọn…' : 'Chọn ảnh'),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            c.image?.name ?? 'Chưa chọn ảnh',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: 'FinzRegular',
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (c.errors['image'] != null) error(c.errors['image']!),
                    const SizedBox(height: 13),
                  ],
                  field(
                    c.after
                        ? 'Ngân sách trước giao dịch (đ)'
                        : 'Ngân sách còn lại (đ)',
                    budget,
                    'Ví dụ 500.000',
                    'spending-budget',
                    c.errors['budget'],
                  ),
                  const SizedBox(height: 13),
                  field(
                    c.after
                        ? 'Số tiền giao dịch (đ)'
                        : 'Giá đã gồm phí giao hàng (đ)',
                    price,
                    'Ví dụ 650.000',
                    'spending-price',
                    c.errors['price'],
                    done: true,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      if (!c.after)
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: TextButton(
                              onPressed: sample,
                              style: smallButton,
                              child: const Text('Thử dữ liệu mẫu'),
                            ),
                          ),
                        )
                      else
                        const Spacer(),
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: reset,
                            style: smallButton,
                            child: const Text('Xóa dữ liệu'),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  FinzButton(
                    label: 'Kiểm tra ngân sách',
                    onPressed: c.picking ? null : submit,
                  ),
                  if (c.result != null || c.message != null)
                    Padding(
                      key: resultKey,
                      padding: const EdgeInsets.only(top: 15),
                      child: Semantics(
                        liveRegion: true,
                        child: Container(
                          padding: const EdgeInsets.all(13),
                          decoration: BoxDecoration(
                            color:
                                c.result?.caution == true || c.message != null
                                ? const Color(0xffffebd7)
                                : const Color(0xffdef8e6),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            c.result?.message ?? c.message!,
                            style: TextStyle(
                              fontSize: 15,
                              height: 1.4,
                              color:
                                  c.result?.caution == true || c.message != null
                                  ? const Color(0xff963f09)
                                  : const Color(0xff125b37),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
  ButtonStyle get smallButton => TextButton.styleFrom(
    foregroundColor: const Color(0xff995009),
    padding: EdgeInsets.zero,
    minimumSize: const Size(0, 32),
    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    textStyle: const TextStyle(fontSize: 13, fontFamily: 'Finz'),
  );
  Widget modeButton(bool after, String title, String label) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: 70),
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: c.after == after ? const Color(0xfffff0bd) : Colors.white,
        border: Border.all(
          color: c.after == after
              ? const Color(0xffff951c)
              : const Color(0xfff5ead8),
          width: 2,
        ),
        borderRadius: BorderRadius.circular(17),
        boxShadow: [
          if (c.after == after)
            const BoxShadow(color: Color(0xffefb74f), offset: Offset(0, 3)),
        ],
      ),
      child: Semantics(
        selected: c.after == after,
        child: TextButton(
          onPressed: () => mode(after),
          style: TextButton.styleFrom(
            foregroundColor: FinzDesign.ink,
            minimumSize: const Size(0, 66),
            padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 10),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: const TextStyle(fontSize: 12, color: Color(0xff995209)),
              ),
              const SizedBox(height: 4),
              Text(label, style: const TextStyle(fontSize: 14)),
            ],
          ),
        ),
      ),
    ),
  );
  Widget explanation(String text) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 9),
    child: Text(
      text,
      style: const TextStyle(
        fontFamily: 'FinzRegular',
        fontSize: 14,
        height: 1.45,
        color: Color(0xff74543a),
      ),
    ),
  );
  Widget error(String text) => Semantics(
    liveRegion: true,
    child: Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Text(
        text,
        style: TextStyle(
          color: Theme.of(context).colorScheme.error,
          fontSize: 12,
        ),
      ),
    ),
  );
  Widget field(
    String label,
    TextEditingController controller,
    String hint,
    String key,
    String? error, {
    bool url = false,
    bool done = false,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: const TextStyle(fontSize: 14)),
      const SizedBox(height: 5),
      Semantics(
        label: label,
        child: TextField(
          key: Key(key),
          controller: controller,
          keyboardType: url
              ? TextInputType.url
              : const TextInputType.numberWithOptions(decimal: true),
          textInputAction: done ? TextInputAction.done : TextInputAction.next,
          autocorrect: false,
          enableSuggestions: false,
          onChanged: (_) => c.touch(),
          onSubmitted: done ? (_) => submit() : null,
          style: const TextStyle(
            fontFamily: 'FinzRegular',
            fontSize: 16,
            height: 1.2,
          ),
          decoration: InputDecoration(
            hintText: hint,
            errorText: error,
            isDense: true,
            constraints: const BoxConstraints(minHeight: 44),
            contentPadding: const EdgeInsets.all(11),
          ),
        ),
      ),
    ],
  );
}
