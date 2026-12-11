import 'dart:typed_data';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Handles image uploads to Firebase Storage with 5 MB max size validation.
class StorageRepository {
  StorageRepository(this._storage);

  final FirebaseStorage _storage;

  static const int maxImageBytes = 5 * 1024 * 1024; // 5 MB

  Future<String> _uploadBytes({
    required String path,
    required Uint8List bytes,
    String contentType = 'image/jpeg',
  }) async {
    if (bytes.lengthInBytes > maxImageBytes) {
      throw ArgumentError('ទំហំរូបភាពមិនត្រូវលើសពី 5 MB ទេ។');
    }
    final ref = _storage.ref(path);
    await ref.putData(bytes, SettableMetadata(contentType: contentType));
    return ref.getDownloadURL();
  }

  Future<String> uploadSalonCover(String salonId, Uint8List bytes) =>
      _uploadBytes(path: 'salons/$salonId/cover.jpg', bytes: bytes);

  Future<String> uploadGalleryPhoto(
    String salonId,
    String photoId,
    Uint8List bytes,
  ) =>
      _uploadBytes(path: 'salons/$salonId/gallery/$photoId.jpg', bytes: bytes);

  Future<String> uploadServicePhoto(
    String salonId,
    String serviceId,
    Uint8List bytes,
  ) =>
      _uploadBytes(
        path: 'salons/$salonId/services/$serviceId.jpg',
        bytes: bytes,
      );

  Future<String> uploadStaffAvatar(
    String salonId,
    String staffId,
    Uint8List bytes,
  ) =>
      _uploadBytes(path: 'salons/$salonId/staff/$staffId.jpg', bytes: bytes);

  Future<String> uploadVerificationDocument(
    String salonId,
    String docId,
    Uint8List bytes,
  ) =>
      _uploadBytes(
        path: 'salons/$salonId/verification/$docId.jpg',
        bytes: bytes,
      );
}

final storageRepositoryProvider = Provider<StorageRepository>(
  (_) => StorageRepository(FirebaseStorage.instance),
);
