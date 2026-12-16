import 'package:flutter_starter/core/network/asset_url.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const base = 'https://api.example.com/';

  test('keeps full URLs and empty paths as they are', () {
    expect(
      resolveAssetUrl('https://cdn.example.com/a.png', baseUrl: base),
      'https://cdn.example.com/a.png',
    );
    expect(resolveAssetUrl('', baseUrl: base), '');
  });

  test('joins relative paths to the base, with or without slashes', () {
    expect(
      resolveAssetUrl('uploads/a.png', baseUrl: base),
      'https://api.example.com/uploads/a.png',
    );
    expect(
      resolveAssetUrl('/uploads/a.png', baseUrl: base),
      'https://api.example.com/uploads/a.png',
    );
  });

  test('completes protocol-relative URLs with https', () {
    expect(
      resolveAssetUrl('//cdn.example.com/a.png', baseUrl: base),
      'https://cdn.example.com/a.png',
    );
  });
}
