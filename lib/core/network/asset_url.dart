import 'package:flutter_starter/core/config/env.dart';

/// Turns an image path from the API into a full URL, so widgets only ever
/// receive full URLs. Models call it in `toEntity()`.
///
/// Full URLs and empty strings pass through; a protocol-relative URL
/// (`//cdn.example.com/a.png`) gets `https:`; a relative path
/// (`uploads/a.png`, `/uploads/a.png`) is joined to [baseUrl], which
/// defaults to `Env.assetBaseUrl`.
String resolveAssetUrl(String path, {String? baseUrl}) {
  final uri = Uri.tryParse(path);
  if (path.isEmpty || uri == null || uri.hasScheme) return path;
  if (uri.hasAuthority) return 'https:$path';
  final base = (baseUrl ?? Env.assetBaseUrl).replaceFirst(_trailingSlashes, '');
  return '$base/${path.replaceFirst(_leadingSlashes, '')}';
}

final RegExp _trailingSlashes = RegExp(r'/+$');
final RegExp _leadingSlashes = RegExp('^/+');
