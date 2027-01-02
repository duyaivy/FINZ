import 'package:image_picker/image_picker.dart';

class ReceiptImage {
  const ReceiptImage({required this.name, required this.path});
  final String name;

  /// Ephemeral local handle; never logged, persisted or sent over HTTP.
  final String path;
}

abstract interface class ReceiptPicker {
  Future<ReceiptImage?> pick();
}

class NativeReceiptPicker implements ReceiptPicker {
  @override
  Future<ReceiptImage?> pick() async {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      requestFullMetadata: false,
    );
    return file == null ? null : ReceiptImage(name: file.name, path: file.path);
  }
}
