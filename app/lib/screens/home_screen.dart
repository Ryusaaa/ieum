import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ieum_app/assets/asset_catalog.dart';
import 'package:ieum_app/routing/app_router.dart';
import 'package:ieum_app/state/session_controller.dart';
import 'package:ieum_app/theme/ieum_tokens.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  static const double _tileSize = 72;
  static const double _avatarThumb = 48;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Beranda Ieum'),
        actions: [
          IconButton(
            onPressed: () => context.go(IeumRoutes.stats),
            icon: const Icon(Icons.bar_chart_outlined),
            tooltip: 'Statistik',
          ),
          IconButton(
            onPressed: () => context.go(IeumRoutes.profile),
            icon: const Icon(Icons.person_outline),
            tooltip: 'Profil',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(IeumSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: ListTile(
                leading: Image.asset(
                  AssetCatalog.resolve(profile.avatarConfig.assetId()),
                  width: _avatarThumb,
                  height: _avatarThumb,
                ),
                title: Text(profile.displayName, style: textTheme.titleMedium),
                subtitle: Text(
                  'Lv.${profile.stats.level} • ${profile.stats.exp} EXP • Streak ${profile.stats.streakDays}d • ${profile.preferredLanguage.label}',
                  style: textTheme.bodySmall,
                ),
              ),
            ),
            const SizedBox(height: IeumSpacing.md),
            Text('Jalur Belajar', style: textTheme.titleMedium),
            const SizedBox(height: IeumSpacing.md),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                InkWell(
                  onTap: () => context.go(IeumRoutes.hangul),
                  child: Column(
                    children: [
                      Image.asset(
                        AssetCatalog.resolve(
                            'world.hangul.hangul_tile_consonant'),
                        width: _tileSize,
                        height: _tileSize,
                      ),
                      Text('Hangul', style: textTheme.bodySmall),
                    ],
                  ),
                ),
                InkWell(
                  onTap: () => context.go(IeumRoutes.flashcards),
                  child: Column(
                    children: [
                      Image.asset(
                        AssetCatalog.resolve(
                            'world.learning_objects.srs_flashcard'),
                        width: _tileSize,
                        height: _tileSize,
                      ),
                      Text('Flashcard', style: textTheme.bodySmall),
                    ],
                  ),
                ),
                InkWell(
                  onTap: () => context.go(IeumRoutes.topik),
                  child: Column(
                    children: [
                      Image.asset(
                        AssetCatalog.resolve(
                            'world.topik_objects.topik_timer_target'),
                        width: _tileSize,
                        height: _tileSize,
                      ),
                      Text('TOPIK', style: textTheme.bodySmall),
                    ],
                  ),
                ),
                InkWell(
                  onTap: () => context.go(IeumRoutes.tutor),
                  child: Column(
                    children: [
                      Image.asset(
                        AssetCatalog.resolve(
                            'world.learning_objects.tutor_chat_bubble'),
                        width: _tileSize,
                        height: _tileSize,
                      ),
                      Text('Tutor', style: textTheme.bodySmall),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
