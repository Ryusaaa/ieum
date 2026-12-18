import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ieum_app/core/feedback/feedback_service.dart';
import 'package:ieum_app/core/l10n/ieum_l10n.dart';
import 'package:ieum_app/core/motion/motion_scope.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';
import 'package:ieum_app/core/widgets/block_progress.dart';
import 'package:ieum_app/core/widgets/count_up.dart';
import 'package:ieum_app/core/widgets/ieum_sheet.dart';
import 'package:ieum_app/core/widgets/pressable_block.dart';
import 'package:ieum_app/core/widgets/stagger_in.dart';
import 'package:ieum_app/core/widgets/voxel_button.dart';
import 'package:ieum_app/features/rewards/celebration_dialog.dart';
import 'package:ieum_app/models/profile_models.dart';
import 'package:ieum_app/routing/app_router.dart';

class WidgetGalleryScreen extends StatefulWidget {
  const WidgetGalleryScreen({super.key});

  @override
  State<WidgetGalleryScreen> createState() => _WidgetGalleryScreenState();
}

class _WidgetGalleryScreenState extends State<WidgetGalleryScreen> {
  bool _reduceMotion = false;
  int _exp = 120;
  int _progressBlocks = 4;
  int _staggerSeed = 0;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return MotionScope(
      reduceMotionOverride: _reduceMotion,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Widget Gallery'),
          leading: IconButton(
            onPressed: () {
              IeumFeedback.play(FeedbackType.tap);
              context.go(IeumRoutes.home);
            },
            icon: const Icon(Icons.arrow_back),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.all(IeumSpace.m),
          children: [
            _buildReduceMotionCard(textTheme),
            const SizedBox(height: IeumSpace.m),
            _buildButtonsSection(textTheme),
            const SizedBox(height: IeumSpace.m),
            _buildProgressAndCountSection(textTheme),
            const SizedBox(height: IeumSpace.m),
            _buildSheetAndRouteSection(textTheme),
            const SizedBox(height: IeumSpace.m),
            _buildBigMomentsSection(textTheme),
            const SizedBox(height: IeumSpace.m),
            _buildStaggerSection(textTheme),
          ],
        ),
      ),
    );
  }

  Widget _buildReduceMotionCard(TextTheme textTheme) {
    return PressableBlock(
      onTap: () => setState(() => _reduceMotion = !_reduceMotion),
      feedbackType: FeedbackType.toggle,
      padding: const EdgeInsets.symmetric(
        horizontal: IeumSpace.m,
        vertical: IeumSpace.s,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Reduce Motion', style: textTheme.titleMedium),
                Text(
                  _reduceMotion ? 'Aktif (fade/instan)' : 'Nonaktif (spring)',
                  style: textTheme.bodySmall,
                ),
              ],
            ),
          ),
          Switch(
            value: _reduceMotion,
            onChanged: (v) {
              IeumFeedback.play(FeedbackType.toggle);
              setState(() => _reduceMotion = v);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildButtonsSection(TextTheme textTheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('VoxelButton & PressableBlock', style: textTheme.titleMedium),
        const SizedBox(height: IeumSpace.s),
        Wrap(
          spacing: IeumSpace.s,
          runSpacing: IeumSpace.s,
          children: [
            VoxelButton(
              label: 'Primary',
              variant: VoxelButtonVariant.primary,
              onTap: () {},
            ),
            VoxelButton(
              label: 'Secondary',
              variant: VoxelButtonVariant.secondary,
              onTap: () {},
            ),
            VoxelButton(
              label: 'Success',
              variant: VoxelButtonVariant.success,
              feedbackType: FeedbackType.correct,
              onTap: () {},
            ),
            VoxelButton(
              label: 'Danger',
              variant: VoxelButtonVariant.danger,
              feedbackType: FeedbackType.wrong,
              onTap: () {},
            ),
            VoxelButton(
              label: 'Surface',
              variant: VoxelButtonVariant.surface,
              onTap: () {},
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildProgressAndCountSection(TextTheme textTheme) {
    return PressableBlock(
      padding: const EdgeInsets.all(IeumSpace.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('BlockProgress & CountUp', style: textTheme.titleMedium),
              CountUp(
                value: _exp,
                suffix: ' EXP',
                style: textTheme.titleMedium?.copyWith(
                  color: context.ieumTokens.textSecondary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: IeumSpace.m),
          BlockProgress(value: _progressBlocks / 10, totalBlocks: 10),
          const SizedBox(height: IeumSpace.m),
          Row(
            children: [
              Expanded(
                child: VoxelButton(
                  label: '+1 Blok',
                  variant: VoxelButtonVariant.surface,
                  feedbackType: FeedbackType.blockPlace,
                  onTap: () {
                    setState(() {
                      _progressBlocks = (_progressBlocks + 1) % 11;
                    });
                  },
                ),
              ),
              const SizedBox(width: IeumSpace.s),
              Expanded(
                child: VoxelButton(
                  label: '+50 EXP',
                  variant: VoxelButtonVariant.primary,
                  onTap: () => setState(() => _exp += 50),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSheetAndRouteSection(TextTheme textTheme) {
    return Row(
      children: [
        Expanded(
          child: VoxelButton(
            label: 'Buka IeumSheet',
            variant: VoxelButtonVariant.secondary,
            onTap: () {
              showIeumSheet<void>(
                context: context,
                builder: (_) => Padding(
                  padding: const EdgeInsets.all(IeumSpace.l),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('IeumSheet Detent', style: textTheme.titleMedium),
                      const SizedBox(height: IeumSpace.s),
                      Text(
                        'Tarik handle ke atas untuk penuh atau ke bawah untuk menutup.',
                        style: textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(width: IeumSpace.s),
        Expanded(
          child: VoxelButton(
            label: 'Push Swipe Route',
            variant: VoxelButtonVariant.surface,
            onTap: () => context.push(IeumRoutes.widgetGalleryDetail),
          ),
        ),
      ],
    );
  }

  Widget _buildBigMomentsSection(TextTheme textTheme) {
    const previewProfile = UserProfile(
      userId: 'gallery',
      displayName: 'Minji',
      targetTopikLevel: 2,
      preferredLanguage: PreferredLanguage.id,
      avatarConfig: AvatarConfig(
        base: 'default',
        preset: 'preset_01',
        palette: {'background': '#26346E'},
      ),
      stats: ProfileStats(
        level: 3,
        exp: 240,
        streakDays: 7,
        longestStreakDays: 10,
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Momen Besar (§4.2)', style: textTheme.titleMedium),
        const SizedBox(height: IeumSpace.s),
        Wrap(
          spacing: IeumSpace.s,
          runSpacing: IeumSpace.s,
          children: CelebrationKind.values.map((kind) {
            return VoxelButton(
              label: kind.name,
              variant: VoxelButtonVariant.primary,
              onTap: () => showCelebrationMoment(
                context: context,
                kind: kind,
                profile: previewProfile,
                l10n: IeumL10n.of(PreferredLanguage.id),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildStaggerSection(TextTheme textTheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('StaggerIn', style: textTheme.titleMedium),
            VoxelButton(
              label: 'Putar Ulang',
              variant: VoxelButtonVariant.surface,
              padding: const EdgeInsets.symmetric(
                horizontal: IeumSpace.m,
                vertical: IeumSpace.s,
              ),
              onTap: () => setState(() => _staggerSeed++),
            ),
          ],
        ),
        const SizedBox(height: IeumSpace.s),
        ...List.generate(
          3,
          (idx) => Padding(
            key: ValueKey('stagger-$_staggerSeed-$idx'),
            padding: const EdgeInsets.only(bottom: IeumSpace.s),
            child: StaggerIn(
              index: idx,
              child: PressableBlock(
                onTap: () {},
                padding: const EdgeInsets.all(IeumSpace.m),
                child: Row(
                  children: [
                    Text('Tahap ${idx + 1}', style: textTheme.bodyMedium),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class WidgetGalleryDetailScreen extends StatelessWidget {
  const WidgetGalleryDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('IeumPageRoute Detail')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(IeumSpace.l),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Geser dari tepi kiri untuk kembali',
                style: textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: IeumSpace.m),
              VoxelButton(
                label: 'Kembali',
                variant: VoxelButtonVariant.secondary,
                onTap: () => context.pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
