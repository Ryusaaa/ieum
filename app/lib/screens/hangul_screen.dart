import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ieum_app/assets/asset_catalog.dart';
import 'package:ieum_app/domain/hangul_catalog.dart';
import 'package:ieum_app/routing/app_router.dart';
import 'package:ieum_app/theme/ieum_tokens.dart';

class HangulScreen extends StatelessWidget {
  const HangulScreen({super.key});

  static const double _tileThumb = 56;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Huruf Hangul'),
        leading: IconButton(
          onPressed: () => context.go(IeumRoutes.home),
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(IeumSpacing.md),
        children: [
          _section(context, 'Konsonan', 'world.hangul.hangul_tile_consonant',
              HangulKind.consonant),
          const SizedBox(height: IeumSpacing.md),
          _section(context, 'Vokal', 'world.hangul.hangul_tile_vowel',
              HangulKind.vowel),
          const SizedBox(height: IeumSpacing.md),
          _section(context, 'Suku Kata', 'world.hangul.hangul_tile_syllable',
              HangulKind.syllable),
          const SizedBox(height: IeumSpacing.sm),
          Text('Ketuk kartu di latihan berikutnya untuk menguji pelafalan.',
              style: textTheme.bodySmall),
        ],
      ),
    );
  }

  Widget _section(
      BuildContext context, String title, String assetId, HangulKind kind) {
    final textTheme = Theme.of(context).textTheme;
    final items = HangulCatalog.byKind(kind);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(IeumSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Image.asset(AssetCatalog.resolve(assetId),
                    width: _tileThumb, height: _tileThumb),
                const SizedBox(width: IeumSpacing.sm),
                Text(title, style: textTheme.titleMedium),
              ],
            ),
            const SizedBox(height: IeumSpacing.sm),
            Wrap(
              spacing: IeumSpacing.sm,
              runSpacing: IeumSpacing.sm,
              children: items
                  .map(
                    (e) => Chip(label: Text('${e.glyph}  (${e.romanization})')),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }
}
