import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ieum_app/assets/asset_catalog.dart';

void main() {
  group('R3 2D voxel menu icons & D-013 3D scope guard', () {
    test('all R3 menu icons and v0.4 nav sprites resolve and exist', () {
      const iconIds = [
        'ui.icon.menu_library',
        'ui.icon.menu_hangul',
        'ui.icon.menu_grammar',
        'ui.icon.menu_room',
        'ui.icon.menu_translate',
      ];
      const navSpriteIds = [
        'sprite.v04.ui_nav_home_active',
        'sprite.v04.ui_nav_learn_active',
        'sprite.v04.ui_nav_topik_active',
        'sprite.v04.ui_nav_tutor_active',
        'sprite.v04.ui_nav_profile_active',
      ];

      for (final id in iconIds) {
        final relPath = AssetCatalog.resolve(id);
        expect(relPath, startsWith('assets/ui/icons/'));
        expect(relPath, endsWith('.webp'));
        final file = File(relPath);
        expect(file.existsSync(), isTrue, reason: '$relPath must exist');
        final bytes = file.lengthSync();
        expect(bytes, greaterThan(0));
        expect(bytes, lessThan(16 * 1024));
      }

      for (final id in navSpriteIds) {
        final relPath = AssetCatalog.resolve(id);
        expect(relPath, startsWith('assets/sprites/v0_4/'));
        expect(relPath, endsWith('.webp'));
        final file = File(relPath);
        expect(file.existsSync(), isTrue, reason: '$relPath must exist');
        expect(file.lengthSync(), greaterThan(0));
      }
    });

    test(
        'no 3D flutter_scene widgets appear in practice, content, settings, or nav',
        () {
      const restrictedDirs = [
        'lib/features/practice',
        'lib/features/content',
        'lib/features/settings',
      ];
      const forbiddenTokens = [
        'flutter_scene',
        'Voxel3DStage',
        'DashboardVoxelShowcase',
      ];

      for (final dirPath in restrictedDirs) {
        final dir = Directory(dirPath);
        expect(dir.existsSync(), isTrue, reason: '$dirPath must exist');
        for (final entity in dir.listSync(recursive: true)) {
          if (entity is! File || !entity.path.endsWith('.dart')) {
            continue;
          }
          final content = entity.readAsStringSync();
          for (final token in forbiddenTokens) {
            expect(
              content.contains(token),
              isFalse,
              reason: '${entity.path} must not contain $token',
            );
          }
        }
      }

      final navContent =
          File('lib/core/widgets/ieum_bottom_nav.dart').readAsStringSync();
      for (final token in forbiddenTokens) {
        expect(navContent.contains(token), isFalse);
      }
    });
  });
}
