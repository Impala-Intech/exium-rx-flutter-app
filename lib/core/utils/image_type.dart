import 'dart:typed_data';

/// An image type the API accepts for a profile photo.
enum ImageType {
  png('png', 'png'),
  jpeg('jpg', 'jpeg'),
  webp('webp', 'webp');

  const ImageType(this.extension, this.subtype);

  final String extension;

  /// The part after "image/" in its MIME type.
  final String subtype;
}

/// The type from the first bytes, the same check as the API's; null for any
/// other file.
ImageType? imageTypeOf(Uint8List bytes) {
  bool startsWith(List<int> prefix, [int offset = 0]) {
    if (bytes.length < offset + prefix.length) return false;
    for (var i = 0; i < prefix.length; i++) {
      if (bytes[offset + i] != prefix[i]) return false;
    }
    return true;
  }

  if (startsWith([0x89, 0x50, 0x4E, 0x47])) return ImageType.png;
  if (startsWith([0xFF, 0xD8, 0xFF])) return ImageType.jpeg;
  if (startsWith('RIFF'.codeUnits) && startsWith('WEBP'.codeUnits, 8)) {
    return ImageType.webp;
  }
  return null;
}
