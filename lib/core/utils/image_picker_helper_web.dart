// ignore: avoid_web_libraries_in_flutter, deprecated_member_use
import 'dart:html' as html;
import 'dart:async';
import 'dart:typed_data';

import 'picked_image_data.dart';

Future<PickedImageData?> pickImageFile() async {
  final input = html.FileUploadInputElement()..accept = 'image/*';
  final completer = Completer<PickedImageData?>();
  StreamSubscription<html.Event>? changeSub;
  StreamSubscription<html.Event>? focusSub;

  void cleanup() {
    changeSub?.cancel();
    focusSub?.cancel();
  }

  changeSub = input.onChange.listen((_) async {
    cleanup();
    final files = input.files;
    if (files == null || files.isEmpty) {
      if (!completer.isCompleted) completer.complete(null);
      return;
    }
    final file = files.first;
    final reader = html.FileReader();
    reader.readAsArrayBuffer(file);
    await reader.onLoadEnd.first;
    final result = reader.result;
    if (result is Uint8List) {
      if (!completer.isCompleted) {
        completer.complete(
          PickedImageData(
            bytes: result,
            name: file.name,
            mimeType: file.type.isNotEmpty ? file.type : 'image/jpeg',
          ),
        );
      }
    } else if (result is ByteBuffer) {
      if (!completer.isCompleted) {
        completer.complete(
          PickedImageData(
            bytes: result.asUint8List(),
            name: file.name,
            mimeType: file.type.isNotEmpty ? file.type : 'image/jpeg',
          ),
        );
      }
    } else {
      if (!completer.isCompleted) completer.complete(null);
    }
  });

  // Handle dialog cancellation when window regains focus without onChange firing.
  focusSub = html.window.onFocus.listen((_) {
    Future<void>.delayed(const Duration(milliseconds: 350), () {
      if (!completer.isCompleted) {
        cleanup();
        completer.complete(null);
      }
    });
  });

  input.click();
  return completer.future;
}
