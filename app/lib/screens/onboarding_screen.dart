import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ieum_app/assets/asset_catalog.dart';
import 'package:ieum_app/routing/app_router.dart';
import 'package:ieum_app/theme/ieum_tokens.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  static const double _heroSize = 128;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('이음 Ieum')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(IeumSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                AssetCatalog.resolve('characters.tutor_ieum_happy'),
                width: _heroSize,
                height: _heroSize,
              ),
              const SizedBox(height: IeumSpacing.md),
              Text('이음', style: textTheme.headlineMedium),
              const SizedBox(height: IeumSpacing.sm),
              Text(
                'Persiapan TOPIK & Hangul dalam dunia voxel.',
                style: textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: IeumSpacing.lg),
              FilledButton(
                onPressed: () => context.go(IeumRoutes.home),
                child: const Text('Mulai Belajar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
