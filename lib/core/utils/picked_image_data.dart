import 'dart:typed_data';

class PickedImageData {
  const PickedImageData({
    required this.bytes,
    required this.name,
    required this.mimeType,
  });

  final Uint8List bytes;
  final String name;
  final String mimeType;
}
