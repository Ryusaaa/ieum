import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ieum_app/assets/asset_catalog.dart';
import 'package:ieum_app/domain/readiness_calculator.dart';
import 'package:ieum_app/routing/app_router.dart';
import 'package:ieum_app/state/session_controller.dart';
import 'package:ieum_app/state/srs_controller.dart';
import 'package:ieum_app/theme/ieum_tokens.dart';

class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  static const double _iconSize = 64;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final deck = ref.watch(srsProvider);
    final textTheme = Theme.of(context).textTheme;
    final mastered = deck.cards.where((c) => c.state.repetitions >= 2).length;
    final readiness = ReadinessCalculator.computePercent(
      masteredCards: mastered,
      totalCards: deck.cards.length,
      avgTopikScore: 0,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistik & Kesiapan'),
        leading: IconButton(
          onPressed: () => context.go(IeumRoutes.home),
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(IeumSpacing.md),
        children: [
          Card(
            child: ListTile(
              leading: Image.asset(
                AssetCatalog.resolve('world.learning_objects.progress_trophy'),
                width: _iconSize,
                height: _iconSize,
              ),
              title: Text(
                  'Level ${profile.stats.level} • ${profile.stats.exp} EXP',
                  style: textTheme.titleMedium),
              subtitle: Text('Streak ${profile.stats.streakDays} hari',
                  style: textTheme.bodySmall),
            ),
          ),
          const SizedBox(height: IeumSpacing.md),
          Card(
            child: ListTile(
              leading: Image.asset(
                AssetCatalog.resolve('world.topik_objects.topik_timer_target'),
                width: _iconSize,
                height: _iconSize,
              ),
              title: Text('Kesiapan TOPIK: $readiness%',
                  style: textTheme.titleMedium),
              subtitle: Text(
                'Kosakata dikuasai: $mastered / ${deck.cards.length}',
                style: textTheme.bodySmall,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
