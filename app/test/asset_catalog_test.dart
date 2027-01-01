import 'package:flutter_test/flutter_test.dart';
import 'package:ieum_app/assets/asset_catalog.dart';

void main() {
  test('resolves known manifest asset ids to webp paths', () {
    expect(
      AssetCatalog.resolve('sprite.v04.chr_tutor_idle'),
      'assets/sprites/v0_4/chr_tutor_idle.webp',
    );
    expect(
      AssetCatalog.resolve('world.hangul.hangul_tile_consonant'),
      'assets/world/hangul/hangul_tile_consonant.webp',
    );
  });

  test('throws ArgumentError on unknown asset id', () {
    expect(
      () => AssetCatalog.resolve('unknown.asset'),
      throwsArgumentError,
    );
  });
}
