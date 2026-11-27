import 'dart:convert';
import 'dart:typed_data';

import 'package:image/image.dart' as img;

/// Maximum target binary size per compressed attachment stored in Firestore.
const int kMaxIssueImageBytes = 120 * 1024;

/// Compresses and resizes [rawBytes] into a lightweight JPEG suitable for
/// inline Firestore `data:image/jpeg;base64,...` attachment storage.
Uint8List compressForFirestore(
  Uint8List rawBytes, {
  int maxDimension = 720,
  int maxBytes = kMaxIssueImageBytes,
}) {
  final decoded = img.decodeImage(rawBytes);
  if (decoded == null) {
    return rawBytes;
  }

  var working = decoded;
  if (working.width > maxDimension || working.height > maxDimension) {
    if (working.width >= working.height) {
      working = img.copyResize(working, width: maxDimension);
    } else {
      working = img.copyResize(working, height: maxDimension);
    }
  }

  const qualities = <int>[68, 54, 42, 30];
  late Uint8List encoded;
  for (final quality in qualities) {
    encoded = Uint8List.fromList(img.encodeJpg(working, quality: quality));
    if (encoded.length <= maxBytes) {
      return encoded;
    }
  }

  // Final downscale pass if an image still exceeds maxBytes.
  final smaller = img.copyResize(
    working,
    width: (working.width * 0.7).round().clamp(240, maxDimension),
  );
  return Uint8List.fromList(img.encodeJpg(smaller, quality: 36));
}

/// Encodes JPEG [bytes] as a base64 data URI for cross-platform `Image.memory` display.
String encodeJpegDataUri(Uint8List bytes) =>
    'data:image/jpeg;base64,${base64Encode(bytes)}';

/// Decodes a `data:image/...;base64,...` string into raw bytes, or `null` if invalid.
Uint8List? tryDecodeImageDataUri(String value) {
  if (!value.startsWith('data:image/')) return null;
  final commaIndex = value.indexOf(',');
  if (commaIndex < 0 || commaIndex + 1 >= value.length) return null;
  try {
    return base64Decode(value.substring(commaIndex + 1));
  } catch (_) {
    return null;
  }
}
