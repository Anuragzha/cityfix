import 'dart:typed_data';

import 'package:citizen_app/core/utils/image_compression.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

void main() {
  test('compressForFirestore shrinks large PNG into <=120KB JPEG data URI', () {
    final source = img.Image(width: 1400, height: 1050);
    for (var y = 0; y < source.height; y += 2) {
      for (var x = 0; x < source.width; x += 2) {
        source.setPixelRgb(x, y, x % 255, y % 255, (x + y) % 255);
      }
    }
    final pngBytes = Uint8List.fromList(img.encodePng(source));

    final compressed = compressForFirestore(pngBytes);
    expect(compressed.length, lessThanOrEqualTo(kMaxIssueImageBytes));

    final uri = encodeJpegDataUri(compressed);
    expect(uri.startsWith('data:image/jpeg;base64,'), isTrue);

    final decoded = tryDecodeImageDataUri(uri);
    expect(decoded, isNotNull);
    expect(decoded!.length, compressed.length);
  });

  test('tryDecodeImageDataUri returns null for non-data URLs', () {
    expect(tryDecodeImageDataUri('https://example.com/photo.jpg'), isNull);
    expect(tryDecodeImageDataUri('media_123'), isNull);
  });
}
