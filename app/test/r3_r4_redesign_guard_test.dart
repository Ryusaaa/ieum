import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ieum_app/assets/asset_catalog.dart';

void main() {
  group('R3 2D voxel menu icons & D-013 3D scope guard', () {
    test('all 10 R3 menu and nav icons resolve and exist under 16 KB', () {
      const iconIds = [
        'ui.icon.nav_home',
        'ui.icon.nav_study',
        'ui.icon.nav_topik',
        'ui.icon.nav_tutor',
        'ui.icon.nav_profile',
        'ui.icon.menu_library',
        'ui.icon.menu_hangul',
        'ui.icon.menu_grammar',
        'ui.icon.menu_room',
        'ui.icon.menu_translate',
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
