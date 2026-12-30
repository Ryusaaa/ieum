import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ieum_app/assets/asset_catalog.dart';
import 'package:ieum_app/assets/v04_sprite_manifest.dart';
import 'package:ieum_app/core/l10n/ieum_l10n.dart';
import 'package:ieum_app/core/motion/motion_scope.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';
import 'package:ieum_app/core/widgets/block_progress.dart';
import 'package:ieum_app/core/widgets/ieum_bottom_nav.dart';
import 'package:ieum_app/core/widgets/pressable_block.dart';
import 'package:ieum_app/core/widgets/sprite_sheet_player.dart';
import 'package:ieum_app/core/widgets/voxel_button.dart';
import 'package:ieum_app/domain/topik_scoring_engine.dart';
import 'package:ieum_app/features/avatar/avatar_state.dart';
import 'package:ieum_app/features/content/content_models.dart';
import 'package:ieum_app/features/dashboard/dashboard_screen.dart';
import 'package:ieum_app/features/practice/flashcard_screen.dart';
import 'package:ieum_app/features/practice/grammar_screen.dart';
import 'package:ieum_app/features/practice/topik_content_adapter.dart';
import 'package:ieum_app/features/practice/topik_setup_sheet.dart';
import 'package:ieum_app/features/profile/profile_screen.dart';
import 'package:ieum_app/features/voxel/voxel_avatar_view.dart';
import 'package:ieum_app/models/profile_models.dart';
import 'package:ieum_app/state/topik_controller.dart';
import 'package:ieum_app/theme/ieum_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('U1 Theme & Navigation 32dp Polish', () {
    testWidgets(
        'Light and Dark themes render block components cleanly at 390dp',
        (tester) async {
      final darkTokens = IeumThemeTokens.dark();
      expect(darkTokens.dangerText, isNot(IeumColors.clay));

      for (final theme in [IeumTheme.light(), IeumTheme.dark()]) {
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: MotionScope(
              reduceMotionOverride: true,
              child: Scaffold(
                body: SizedBox(
                  width: 390,
                  child: Column(
                    children: [
                      PressableBlock(
                        onTap: () {},
                        child: const Text('Kartu Blok'),
                      ),
                      const SizedBox(height: IeumSpace.s),
                      VoxelButton(label: 'Mulai', onTap: () {}),
                      const SizedBox(height: IeumSpace.s),
                      const BlockProgress(value: 0.6),
                    ],
                  ),
                ),
                bottomNavigationBar: IeumBottomNav(
                  currentIndex: 0,
                  l10n: IeumL10n.of(PreferredLanguage.id),
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(find.byType(SpriteSheetPlayer), findsNWidgets(5));
      }
    });
  });

  group('U2 Redesign Blueprint P0-P2 Fixes', () {
    testWidgets('Flashcard hides romanization before reveal and shows after',
        (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MotionScope(
            reduceMotionOverride: true,
            child: MaterialApp(
              theme: IeumTheme.light(),
              home: const LessonPracticeScreen(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('이음'), findsOneWidget);
      expect(find.text('ieum'), findsNothing);

      await tester.tap(find.text('이음'));
      await tester.pumpAndSettle();

      expect(find.text('ieum'), findsOneWidget);
    });

    testWidgets(
        'DashboardScreen mounts 4-island map and UserProfileScreen mounts student card and v0.4 outfits',
        (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MotionScope(
            reduceMotionOverride: true,
            child: MaterialApp(
              theme: IeumTheme.light(),
              home: const DashboardScreen(),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(
          find.byKey(const ValueKey('dashboard_island_map')), findsOneWidget);
      expect(find.byKey(const ValueKey('dashboard_island_1')), findsOneWidget);
      expect(find.byKey(const ValueKey('dashboard_island_4')), findsOneWidget);
      expect(find.byType(VoxelAvatarView), findsWidgets);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(
        ProviderScope(
          child: MotionScope(
            reduceMotionOverride: true,
            child: MaterialApp(
              theme: IeumTheme.light(),
              home: const UserProfileScreen(),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('이음 학생증'), findsOneWidget);
      expect(find.text('Hoodie'), findsOneWidget);
      expect(find.text('Seragam'), findsOneWidget);
      expect(find.text('Hanbok'), findsOneWidget);
      expect(find.byType(VoxelAvatarView), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    test('TopikContentAdapter vocab choices follow UI language', () {
      const items = [
        ContentItem(
          id: '1',
          itemKey: 'k1',
          chapter: 'Bab 1',
          position: 1,
          type: 'kartu_kosakata',
          payload: {'korean': '사과', 'meaning': 'apple', 'meaning_id': 'apel'},
          version: 1,
        ),
        ContentItem(
          id: '2',
          itemKey: 'k2',
          chapter: 'Bab 1',
          position: 2,
          type: 'kartu_kosakata',
          payload: {
            'korean': '학교',
            'meaning': 'school',
            'meaning_id': 'sekolah'
          },
          version: 1,
        ),
        ContentItem(
          id: '3',
          itemKey: 'k3',
          chapter: 'Bab 1',
          position: 3,
          type: 'kartu_kosakata',
          payload: {'korean': '우유', 'meaning': 'milk', 'meaning_id': 'susu'},
          version: 1,
        ),
        ContentItem(
          id: '4',
          itemKey: 'k4',
          chapter: 'Bab 1',
          position: 4,
          type: 'kartu_kosakata',
          payload: {'korean': '물', 'meaning': 'water', 'meaning_id': 'air'},
          version: 1,
        ),
      ];

      final idReport = TopikContentAdapter.adaptBookItems(
        bookSlug: 'b1',
        items: items,
        language: PreferredLanguage.id,
      );
      expect(idReport.questions.first.prompt, 'Arti kata: 사과');
      expect(idReport.questions.first.options, contains('apel'));

      final enReport = TopikContentAdapter.adaptBookItems(
        bookSlug: 'b1',
        items: items,
        language: PreferredLanguage.en,
      );
      expect(enReport.questions.first.prompt, 'Word meaning: 사과');
      expect(enReport.questions.first.options, contains('apple'));
    });

    testWidgets(
        'TopikSetupSheet renders one-tap presets and folds Opsi Lanjutan',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: IeumTheme.light(),
          home: Scaffold(
            body: TopikSetupSheet(
              initialConfig: const TopikSessionConfig(
                scheme: TopikExamScheme.pbt,
                tier: TopikExamTier.topik1,
                mode: TopikPracticeMode.practice,
                selectedSection: null,
                bookSlug: TopikSessionConfig.builtInBookSlug,
                questionCount: 10,
                instantFeedback: true,
                timerEnabled: true,
              ),
              downloadedBooks: const [],
              onStart: (_) {},
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Preset Cepat'), findsOneWidget);
      expect(find.text('Latihan 5 Soal'), findsOneWidget);
      expect(find.text('Opsi Lanjutan'), findsOneWidget);
      expect(find.text('3. Bagian'), findsNothing);

      await tester.tap(find.text('Opsi Lanjutan'));
      await tester.pump();
      expect(find.text('3. Bagian'), findsOneWidget);
    });

    testWidgets('GrammarStudioScreen shows 8-block map and focuses single unit',
        (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MotionScope(
            reduceMotionOverride: true,
            child: MaterialApp(
              theme: IeumTheme.light(),
              home: const GrammarStudioScreen(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Peta 8 Blok'), findsOneWidget);
      await tester.tap(find.textContaining('2.'));
      await tester.pumpAndSettle();

      expect(find.byType(PressableBlock), findsWidgets);
    });
  });

  group('U3 Sprites, Reduce Motion & Avatar Layer Matrix', () {
    test('all 34 active v0.4 sprite sheets exist on disk and match manifest',
        () {
      expect(V04SpriteManifest.specs.length, 34);
      for (final entry in V04SpriteManifest.specs.entries) {
        final assetPath = AssetCatalog.resolve(entry.key);
        final file = File(assetPath).existsSync()
            ? File(assetPath)
            : File('app/$assetPath');
        expect(file.existsSync(), isTrue, reason: 'Missing $assetPath');
        expect(entry.value.frameCount, greaterThan(1));
      }
    });

    testWidgets('SpriteSheetPlayer Reduce Motion uses frame 0 vs last frame',
        (tester) async {
      await tester.pumpWidget(
        const MotionScope(
          reduceMotionOverride: true,
          child: MaterialApp(
            home: Scaffold(
              body: Column(
                children: [
                  SpriteSheetPlayer(
                    assetId: 'sprite.v04.ui_streak_flame_burn',
                    frameCount: 6,
                    loop: true,
                    playing: true,
                    size: 32,
                  ),
                  SpriteSheetPlayer(
                    assetId: 'sprite.v04.ui_nav_home_active',
                    frameCount: 6,
                    loop: false,
                    playing: true,
                    size: 32,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      final transforms = tester
          .widgetList<Transform>(find.byType(Transform))
          .toList(growable: false);
      expect(transforms[0].transform.storage[12], 0);
      expect(transforms[1].transform.storage[12], -(5 * 32));
    });

    test('AvatarLayerCatalog resolves every outfit x hair x accessory cleanly',
        () {
      for (final outfit in AvatarLayerCatalog.outfitItems) {
        for (final hair in AvatarLayerCatalog.hairItems) {
          for (final accessory in AvatarLayerCatalog.accessoryItems) {
            final plan = AvatarLayerCatalog.resolveAssembly(
              hairId: hair.id,
              outfitId: outfit.id,
              accessoryId: accessory.id,
              expressionId: 'happy',
            );
            expect(
              plan.orderedSlots,
              ['base', 'outfit', 'expression', 'hair', 'accessory'],
            );
            expect(plan.hasAnchorConflict, isFalse);
            expect(plan.useCappedHair, accessory.hidesHairTop);
            expect(
              plan.glassesEyeOffsetVoxels,
              accessory.id == 'glasses_01' ? 1 : 0,
            );
          }
        }
      }
    });
  });
}
