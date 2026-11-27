import 'dart:convert';
import 'dart:typed_data';

Uint8List? imageBytes(String? image) {
  if (image == null || image.isEmpty) return null;
  try {
    return base64Decode(image);
  } on FormatException {
    return null;
  }
}
