import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

class ImageUtils {
  /// Converts an image file to base64 string
  static Future<String> convertImageToBase64(String imagePath) async {
    try {
      final file = File(imagePath);
      if (!await file.exists()) {
        throw Exception('Image file does not exist: $imagePath');
      }

      final bytes = await file.readAsBytes();
      debugPrint('📷 ImageUtils: Image file size: ${bytes.length} bytes');

      final base64String = base64Encode(bytes);
      debugPrint(
        '📷 ImageUtils: Base64 string length: ${base64String.length} characters',
      );
      debugPrint(
        '📷 ImageUtils: Base64 string preview (first 100 chars): ${base64String.length > 100 ? base64String.substring(0, 100) : base64String}...',
      );
      debugPrint(
        '📷 ImageUtils: Base64 string preview (last 100 chars): ${base64String.length > 100 ? base64String.substring(base64String.length - 100) : base64String}',
      );

      return base64String;
    } catch (e) {
      debugPrint('Error converting image to base64: $e');
      rethrow;
    }
  }

  /// Checks if a model supports vision capabilities
  static bool isImageCapableModel(String model) {
    final imageCapableModels = ['vision', 'gpt-4o', 'gpt-4'];
    return imageCapableModels.any(
      (modelName) => model.toLowerCase().contains(modelName.toLowerCase()),
    );
  }

  /// Creates the data URL format for images
  static String createImageDataUrl(String base64Image, {String? imagePath}) {
    // Detect MIME type from file extension or default to JPEG
    String mimeType = 'image/jpeg';

    if (imagePath != null) {
      final extension = imagePath.toLowerCase().split('.').last;
      switch (extension) {
        case 'png':
          mimeType = 'image/png';
          break;
        case 'gif':
          mimeType = 'image/gif';
          break;
        case 'webp':
          mimeType = 'image/webp';
          break;
        case 'bmp':
          mimeType = 'image/bmp';
          break;
        case 'jpg':
        case 'jpeg':
        default:
          mimeType = 'image/jpeg';
          break;
      }
    }

    return 'data:$mimeType;base64,$base64Image';
  }

  /// Resizes and encodes an image file to base64 JPEG, supporting high/low detail.
  static Future<String> resizeAndEncodeImage(
    String imagePath, {
    required bool isHighDetail,
  }) async {
    final file = File(imagePath);
    if (!await file.exists()) {
      throw Exception('Image file does not exist: $imagePath');
    }
    final bytes = await file.readAsBytes();
    img.Image? originalImage = img.decodeImage(bytes);
    if (originalImage == null) {
      throw Exception('Unable to decode image: $imagePath');
    }
    img.Image resizedImage;
    if (isHighDetail) {
      // High resolution: Scale down to fit within a 2048x2048 square
      if (originalImage.width > 2048 || originalImage.height > 2048) {
        int targetWidth =
            originalImage.width > originalImage.height ? 2048 : -1;
        int targetHeight =
            originalImage.height > originalImage.width ? 2048 : -1;
        resizedImage = img.copyResize(
          originalImage,
          width: targetWidth,
          height: targetHeight,
        );
      } else {
        resizedImage = originalImage;
      }
      // Further scale down so the shortest side is 768px
      int targetWidth = resizedImage.width < resizedImage.height ? 768 : -1;
      int targetHeight = resizedImage.height < resizedImage.width ? 768 : -1;
      resizedImage = img.copyResize(
        resizedImage,
        width: targetWidth,
        height: targetHeight,
      );
    } else {
      // Low resolution: Scale down so the shortest side is 512px
      int targetWidth = originalImage.width < originalImage.height ? 512 : -1;
      int targetHeight = originalImage.height < originalImage.width ? 512 : -1;
      resizedImage = img.copyResize(
        originalImage,
        width: targetWidth,
        height: targetHeight,
      );
    }
    final base64Image = base64Encode(img.encodeJpg(resizedImage));
    return base64Image;
  }
}

/// Longest edge of a showcase photo, and the size the server accepts.
const int showcasePhotoMaxEdge = 1600;
const int showcasePhotoMaxBytes = 3 * 1024 * 1024;

/// Re-encodes a photo for the showcase: rotated upright, centre-cropped to
/// 4:3 (landscape), at most [showcasePhotoMaxEdge] px on the long edge, JPEG
/// quality 85 and at most [showcasePhotoMaxBytes]. Re-encoding drops all
/// metadata (GPS position, camera, time), which never leaves the device.
///
/// Throws [FormatException] when [source] cannot be decoded. Synchronous and
/// heavy: run it with `compute` for real photos.
Uint8List prepareShowcaseJpeg(Uint8List source) {
  img.Image? decoded;
  try {
    decoded = img.decodeImage(source);
  } on Object {
    decoded = null;
  }
  if (decoded == null || decoded.width < 1 || decoded.height < 1) {
    throw const FormatException('The photo cannot be read.');
  }
  var image = img.bakeOrientation(decoded);
  var cropWidth = image.width;
  var cropHeight = (cropWidth * 3 / 4).round();
  if (cropHeight > image.height) {
    cropHeight = image.height;
    cropWidth = (cropHeight * 4 / 3).round();
  }
  cropWidth = cropWidth.clamp(1, image.width);
  cropHeight = cropHeight.clamp(1, image.height);
  image = img.copyCrop(
    image,
    x: (image.width - cropWidth) ~/ 2,
    y: (image.height - cropHeight) ~/ 2,
    width: cropWidth,
    height: cropHeight,
  );
  if (image.width > showcasePhotoMaxEdge) {
    image = img.copyResize(
      image,
      width: showcasePhotoMaxEdge,
      height: (showcasePhotoMaxEdge * image.height / image.width).round(),
      interpolation: img.Interpolation.average,
    );
  }
  image.exif.clear();
  for (final quality in const [85, 75, 65, 55, 45]) {
    final bytes = Uint8List.fromList(img.encodeJpg(image, quality: quality));
    if (bytes.length <= showcasePhotoMaxBytes) return bytes;
  }
  throw const FormatException('The photo is too large.');
}

/// Long edge of a photo sent to the food photo model, and the size the
/// server accepts after decoding.
const int foodPhotoMaxEdge = 1280;
const int foodPhotoMaxBytes = 5 * 1024 * 1024;

/// Re-encodes [source] as an upright JPEG with its long edge at most
/// [foodPhotoMaxEdge] px, below [foodPhotoMaxBytes]. Re-encoding drops all
/// metadata (GPS position, camera, time).
///
/// Throws [FormatException] when [source] cannot be decoded. Synchronous and
/// heavy: run it with `compute` for real photos.
Uint8List prepareFoodPhotoJpeg(Uint8List source) {
  img.Image? decoded;
  try {
    decoded = img.decodeImage(source);
  } on Object {
    decoded = null;
  }
  if (decoded == null || decoded.width < 1 || decoded.height < 1) {
    throw const FormatException('The photo cannot be read.');
  }
  var image = img.bakeOrientation(decoded);
  final longEdge = image.width > image.height ? image.width : image.height;
  if (longEdge > foodPhotoMaxEdge) {
    final scale = foodPhotoMaxEdge / longEdge;
    image = img.copyResize(
      image,
      width: (image.width * scale).round().clamp(1, foodPhotoMaxEdge),
      height: (image.height * scale).round().clamp(1, foodPhotoMaxEdge),
      interpolation: img.Interpolation.average,
    );
  }
  image.exif.clear();
  for (final quality in const [85, 75, 65, 55, 45]) {
    final bytes = Uint8List.fromList(img.encodeJpg(image, quality: quality));
    if (bytes.length < foodPhotoMaxBytes) return bytes;
  }
  throw const FormatException('The photo is too large.');
}

/// `data:image/jpeg;base64,...` of the photo at [imagePath], ready for the
/// food photo request.
Future<String> foodPhotoDataUrl(String imagePath) async {
  final file = File(imagePath);
  if (!await file.exists()) {
    throw const FormatException('The photo does not exist.');
  }
  final bytes = await file.readAsBytes();
  final jpeg = await compute(prepareFoodPhotoJpeg, bytes);
  return 'data:image/jpeg;base64,${base64Encode(jpeg)}';
}
