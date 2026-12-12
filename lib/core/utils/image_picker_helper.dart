import 'image_picker_helper_stub.dart'
    if (dart.library.html) 'image_picker_helper_web.dart' as impl;
import 'picked_image_data.dart';

export 'picked_image_data.dart';

Future<PickedImageData?> pickImageFile() => impl.pickImageFile();
