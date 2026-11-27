import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../models/citizen_models.dart';
import '../utils/image_compression.dart';

/// Failure thrown when device image selection is denied or unsupported.
class ImageSelectionException implements Exception {
  const ImageSelectionException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Abstraction over `image_picker` enabling clean testing and graceful fallback.
abstract interface class ImagePickerService {
  Future<PickedIssueMedia?> pickImage({required ImageSource source});
}

/// Real device image picker backed by `package:image_picker`.
class DeviceImagePickerService implements ImagePickerService {
  DeviceImagePickerService({ImagePicker? picker})
    : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  @override
  Future<PickedIssueMedia?> pickImage({required ImageSource source}) async {
    try {
      final file = await _picker.pickImage(
        source: source,
        maxWidth: 960,
        maxHeight: 960,
        imageQuality: 72,
      );
      if (file == null) {
        return null;
      }

      final rawBytes = await file.readAsBytes();
      final bytes = compressForFirestore(rawBytes);
      final name = file.name.trim().isNotEmpty
          ? file.name.trim()
          : 'issue_photo.jpg';
      final id = 'media_${DateTime.now().microsecondsSinceEpoch}';

      return PickedIssueMedia(
        id: id,
        name: name,
        path: file.path,
        sourceLabel: source == ImageSource.camera ? 'Camera' : 'Gallery',
        bytes: bytes,
        sizeBytes: bytes.length,
      );
    } on PlatformException catch (error) {
      final detail = error.message?.trim();
      throw ImageSelectionException(
        detail != null && detail.isNotEmpty
            ? detail
            : 'Camera or photo library access is unavailable on this device.',
      );
    } on UnsupportedError {
      throw const ImageSelectionException(
        'Direct camera or gallery selection is not supported in this runtime.',
      );
    } catch (_) {
      throw const ImageSelectionException(
        'Unable to select image right now. Please try another photo.',
      );
    }
  }
}
