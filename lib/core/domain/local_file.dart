import 'dart:typed_data';

/// A file to upload: one on the device ([path]) from the camera, the
/// gallery or a file picker, or bytes the app made ([bytes]: a signature,
/// a generated PDF). Pure data, so use cases and repositories can take it;
/// `ApiClient.upload` turns it into a multipart part.
final class LocalFile {
  /// A file on the device.
  const LocalFile({
    required String this.path,
    required this.name,
    this._sizeBytes,
    this.mimeType,
  }) : bytes = null;

  /// Bytes in memory.
  const LocalFile.fromBytes(
    Uint8List this.bytes, {
    required this.name,
    this.mimeType,
  }) : path = null,
       _sizeBytes = null;

  final String? path;
  final Uint8List? bytes;

  /// The file name the server receives: `photo.jpg`.
  final String name;

  /// `image/jpeg`; when null the server guesses from [name].
  final String? mimeType;

  final int? _sizeBytes;

  /// Size in bytes, when known: check limits before uploading.
  int? get sizeBytes => bytes?.length ?? _sizeBytes;

  @override
  String toString() => 'LocalFile($name, ${sizeBytes ?? '?'} bytes)';
}
