import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ieum_app/assets/asset_catalog.dart';
import 'package:ieum_app/routing/app_router.dart';
import 'package:ieum_app/theme/ieum_tokens.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const double _tileSize = 72;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Beranda Ieum'),
        actions: [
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
            Text('Jalur Belajar', style: textTheme.titleMedium),
            const SizedBox(height: IeumSpacing.md),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Image.asset(
                  AssetCatalog.resolve('world.hangul.hangul_tile_consonant'),
                  width: _tileSize,
                  height: _tileSize,
                ),
                Image.asset(
                  AssetCatalog.resolve('world.learning_objects.srs_flashcard'),
                  width: _tileSize,
                  height: _tileSize,
                ),
                Image.asset(
                  AssetCatalog.resolve(
                      'world.topik_objects.topik_timer_target'),
                  width: _tileSize,
                  height: _tileSize,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
