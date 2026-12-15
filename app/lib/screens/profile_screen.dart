import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ieum_app/assets/asset_catalog.dart';
import 'package:ieum_app/models/profile_models.dart';
import 'package:ieum_app/routing/app_router.dart';
import 'package:ieum_app/state/session_controller.dart';
import 'package:ieum_app/theme/ieum_tokens.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  static const double _avatarSize = 112;
  static const double _presetThumb = 48;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final controller = ref.read(profileProvider.notifier);
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil & Avatar'),
        leading: IconButton(
          onPressed: () => context.go(IeumRoutes.home),
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(IeumSpacing.lg),
        child: Column(
          children: [
            Image.asset(
              AssetCatalog.resolve(profile.avatarConfig.assetId()),
              width: _avatarSize,
              height: _avatarSize,
            ),
            const SizedBox(height: IeumSpacing.sm),
            Text(profile.displayName, style: textTheme.titleMedium),
            Text(
              'Level ${profile.stats.level} • ${profile.stats.exp} EXP • Streak ${profile.stats.streakDays} hari',
              style: textTheme.bodySmall,
            ),
            const SizedBox(height: IeumSpacing.lg),
            Align(
              alignment: Alignment.centerLeft,
              child: Text('Preset Avatar', style: textTheme.titleMedium),
            ),
            const SizedBox(height: IeumSpacing.sm),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: AvatarConfig.allowedPresets.map((preset) {
                final selected = profile.avatarConfig.preset == preset;
                return ChoiceChip(
                  selected: selected,
                  label: Image.asset(
                    AssetCatalog.resolve('characters.avatar_$preset'),
                    width: _presetThumb,
                    height: _presetThumb,
                  ),
                  onSelected: (_) => controller.selectPreset(preset),
                );
              }).toList(),
            ),
            const SizedBox(height: IeumSpacing.lg),
            Align(
              alignment: Alignment.centerLeft,
              child: Text('Bahasa Aplikasi', style: textTheme.titleMedium),
            ),
            const SizedBox(height: IeumSpacing.sm),
            SegmentedButton<PreferredLanguage>(
              segments: PreferredLanguage.values
                  .map((lang) =>
                      ButtonSegment(value: lang, label: Text(lang.label)))
                  .toList(),
              selected: {profile.preferredLanguage},
              onSelectionChanged: (selection) =>
                  controller.setLanguage(selection.first),
            ),
          ],
        ),
      ),
    );
  }
}
