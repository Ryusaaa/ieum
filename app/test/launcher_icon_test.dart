import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';

Future<ui.Image> _decodePng(String path) async {
  final bytes = await File(path).readAsBytes();
  final codec = await ui.instantiateImageCodec(bytes);
  final frame = await codec.getNextFrame();
  return frame.image;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const legacySizes = <String, int>{
    'mdpi': 48,
    'hdpi': 72,
    'xhdpi': 96,
    'xxhdpi': 144,
    'xxxhdpi': 192,
  };

  const adaptiveSizes = <String, int>{
    'mdpi': 108,
    'hdpi': 162,
    'xhdpi': 216,
    'xxhdpi': 324,
    'xxxhdpi': 432,
  };

  test('Android legacy ic_launcher PNGs use opaque Ieum indigo master icon',
      () async {
    for (final entry in legacySizes.entries) {
      final path =
          'android/app/src/main/res/mipmap-${entry.key}/ic_launcher.png';
      final file = File(path);
      expect(file.existsSync(), isTrue, reason: '$path missing');

      final image = await _decodePng(path);
      expect(image.width, entry.value, reason: '$path width');
      expect(image.height, entry.value, reason: '$path height');

      final byteData =
          await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      expect(byteData, isNotNull);
      final r = byteData!.getUint8(0);
      final g = byteData.getUint8(1);
      final b = byteData.getUint8(2);
      final a = byteData.getUint8(3);

      expect(a, 255, reason: '$path top-left alpha must be opaque');
      expect(b, greaterThan(r), reason: '$path top-left must be indigo');
      expect(b, greaterThan(70), reason: '$path top-left blue channel');
      expect(r, lessThan(60), reason: '$path top-left red channel');
      expect(g, lessThan(75), reason: '$path top-left green channel');
    }
  });

  test('Android adaptive and monochrome launcher layers exist at all densities',
      () async {
    final xml = File(
      'android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml',
    ).readAsStringSync();
    expect(xml, contains('@mipmap/ic_launcher_background'));
    expect(xml, contains('@mipmap/ic_launcher_foreground'));
    expect(xml, contains('@mipmap/ic_launcher_monochrome'));

    for (final entry in adaptiveSizes.entries) {
      for (final suffix in const [
        'background',
        'foreground',
        'monochrome',
      ]) {
        final path =
            'android/app/src/main/res/mipmap-${entry.key}/ic_launcher_$suffix.png';
        final file = File(path);
        expect(file.existsSync(), isTrue, reason: '$path missing');
        final image = await _decodePng(path);
        expect(image.width, entry.value, reason: '$path width');
        expect(image.height, entry.value, reason: '$path height');
      }
    }
  });
}
