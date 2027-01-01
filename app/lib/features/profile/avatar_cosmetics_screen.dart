import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ieum_app/core/feedback/feedback_service.dart';
import 'package:ieum_app/core/l10n/ieum_l10n.dart';
import 'package:ieum_app/core/network/ieum_api_client.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';
import 'package:ieum_app/core/widgets/ieum_top_bar.dart';
import 'package:ieum_app/core/widgets/pressable_block.dart';
import 'package:ieum_app/core/widgets/voxel_button.dart';
import 'package:ieum_app/features/auth/auth_controller.dart';
import 'package:ieum_app/features/avatar/avatar_state.dart';
import 'package:ieum_app/features/avatar/voxel_avatar.dart';
import 'package:ieum_app/features/avatar/voxel_avatar_builder.dart';
import 'package:ieum_app/features/voxel/voxel_avatar_view.dart';
import 'package:ieum_app/models/profile_models.dart';
import 'package:ieum_app/state/session_controller.dart';

class AvatarCosmeticsScreen extends ConsumerStatefulWidget {
  const AvatarCosmeticsScreen({super.key});

  @override
  ConsumerState<AvatarCosmeticsScreen> createState() =>
      _AvatarCosmeticsScreenState();
}

class _AvatarCosmeticsScreenState extends ConsumerState<AvatarCosmeticsScreen> {
  static const double _previewAvatarSize = 112;
  static const double _presetImageSize = 72;
  static final Random _random = Random();

  AvatarLayerCategory _category = AvatarLayerCategory.hair;
  IeumCharacterState _previewState = IeumCharacterState.idle;
  bool _saving = false;
  String? _statusMessage;

  Future<void> _saveProfile(IeumL10n l10n) async {
    setState(() {
      _saving = true;
      _statusMessage = null;
    });
    final auth = ref.read(authProvider);
    final profile = ref.read(profileProvider);
    if (!auth.isOfflineMode && auth.accessToken.isNotEmpty) {
      try {
        await ref
            .read(ieumApiClientProvider)
            .updateProfile(accessToken: auth.accessToken, profile: profile);
      } catch (_) {}
    }
    if (!mounted) {
      return;
    }
    IeumFeedback.play(FeedbackType.correct);
    setState(() {
      _saving = false;
      _previewState = IeumCharacterState.celebrate;
      _statusMessage = l10n.profileSaved;
    });
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.ieumTokens;
    final profile = ref.watch(profileProvider);
    final controller = ref.read(profileProvider.notifier);
    final l10n = IeumL10n.of(profile.preferredLanguage);
    final textTheme = Theme.of(context).textTheme;
    final selectedSkin = profile.avatarConfig.palette['skin'] ?? 'base_skin_2';
    const skinTones = [
      ('base_skin_1', IeumColors.skinTone1),
      ('base_skin_2', IeumColors.skinTone2),
      ('base_skin_3', IeumColors.skinTone3),
      ('base_skin_4', IeumColors.skinTone4),
      ('base_skin_5', IeumColors.skinTone5),
    ];
    final categoryLabels = {
      AvatarLayerCategory.hair: l10n.avatarCatHair,
      AvatarLayerCategory.outfit: l10n.avatarCatOutfit,
      AvatarLayerCategory.accessory: l10n.avatarCatAccessory,
      AvatarLayerCategory.expression: l10n.avatarCatExpression,
    };

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            IeumTopBar(title: l10n.profileEditCosmetics),
            Container(
              margin: const EdgeInsets.fromLTRB(
                IeumSpace.m,
                IeumSpace.s,
                IeumSpace.m,
                IeumSpace.s,
              ),
              padding: const EdgeInsets.all(IeumSpace.m),
              decoration: BoxDecoration(
                color: tokens.bannerBackground,
                borderRadius: BorderRadius.circular(IeumRadius.m),
                border: Border.all(color: tokens.border),
              ),
              child: Column(
                children: [
                  RepaintBoundary(
                    child: VoxelAvatar(
                      config: profile.avatarConfig,
                      size: _previewAvatarSize,
                      state: _previewState,
                      useAnimatedSprite: true,
                      enableRotateDrag: true,
                      onTap: () => setState(
                        () => _previewState = IeumCharacterState.cheer,
                      ),
                    ),
                  ),
                  const SizedBox(height: IeumSpace.s),
                  Row(
                    children: [
                      for (final entry in [
                        (IeumCharacterState.wave, l10n.avatarPoseWave),
                        (IeumCharacterState.cheer, l10n.avatarPoseCheer),
                        (
                          IeumCharacterState.celebrate,
                          l10n.avatarPoseCelebrate
                        ),
                      ]) ...[
                        if (entry.$1 != IeumCharacterState.wave)
                          const SizedBox(width: IeumSpace.xs),
                        Expanded(
                          child: PressableBlock(
                            onTap: () =>
                                setState(() => _previewState = entry.$1),
                            backgroundColor: _previewState == entry.$1
                                ? tokens.badgeAccent
                                : tokens.surface,
                            borderColor: _previewState == entry.$1
                                ? tokens.badgeAccentBorder
                                : tokens.border,
                            borderRadius: IeumRadius.s,
                            padding: const EdgeInsets.symmetric(
                              vertical: IeumSpace.xsPlus,
                            ),
                            child: Center(
                              child: Text(
                                entry.$2,
                                style: textTheme.labelSmall?.copyWith(
                                  color: _previewState == entry.$1
                                      ? tokens.onBadgeAccent
                                      : tokens.textPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: CustomScrollView(
                cacheExtent: 240,
                slivers: [
                  SliverPadding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: IeumSpace.m),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            l10n.avatarSkinToneTitle,
                            style: textTheme.titleSmall,
                          ),
                          const SizedBox(height: IeumSpace.s),
                          Row(
                            children: [
                              for (var i = 0; i < skinTones.length; i++) ...[
                                if (i > 0) const SizedBox(width: IeumSpace.s),
                                Expanded(
                                  child: PressableBlock(
                                    onTap: () {
                                      controller.setSkinTone(skinTones[i].$1);
                                      setState(
                                        () => _previewState =
                                            IeumCharacterState.tryOn,
                                      );
                                    },
                                    feedbackType: FeedbackType.avatarPop,
                                    backgroundColor:
                                        selectedSkin == skinTones[i].$1
                                            ? tokens.badgeAccent
                                            : tokens.surface,
                                    borderColor: selectedSkin == skinTones[i].$1
                                        ? tokens.primaryAction
                                        : tokens.border,
                                    borderRadius: IeumRadius.s,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: IeumSpace.s,
                                    ),
                                    child: Center(
                                      child: Container(
                                        width: IeumSpace.l,
                                        height: IeumSpace.l,
                                        decoration: BoxDecoration(
                                          color: skinTones[i].$2,
                                          shape: BoxShape.circle,
                                          border:
                                              Border.all(color: tokens.border),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: IeumSpace.m),
                          Text(l10n.avatarPresets, style: textTheme.titleSmall),
                          const SizedBox(height: IeumSpace.s),
                          Row(
                            children: const [
                              ('preset_01', 'Hoodie'),
                              ('preset_02', 'Seragam'),
                              ('preset_03', 'Hanbok'),
                            ].map((entry) {
                              final preset = entry.$1;
                              final label = entry.$2;
                              final selected =
                                  profile.avatarConfig.preset == preset;
                              return Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: IeumSpace.xs,
                                  ),
                                  child: PressableBlock(
                                    onTap: () {
                                      controller.selectPreset(preset);
                                      setState(
                                        () => _previewState =
                                            IeumCharacterState.tryOn,
                                      );
                                    },
                                    feedbackType: FeedbackType.avatarPop,
                                    backgroundColor: selected
                                        ? tokens.selectedFill
                                        : tokens.surface,
                                    borderColor: selected
                                        ? tokens.selectedBorder
                                        : tokens.border,
                                    borderRadius: IeumRadius.s,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: IeumSpace.s,
                                      horizontal: IeumSpace.xs,
                                    ),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        VoxelAvatarView(
                                          look: avatarLookFrom(
                                            profile.avatarConfig.copyWith(
                                              preset: preset,
                                              layers: AvatarLayers.fromPreset(
                                                preset,
                                              ),
                                            ),
                                          ),
                                          size: _presetImageSize,
                                          animate: false,
                                        ),
                                        const SizedBox(height: IeumSpace.xs),
                                        Text(
                                          label,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style:
                                              textTheme.labelMedium?.copyWith(
                                            fontWeight: FontWeight.w700,
                                            color: selected
                                                ? tokens.onSelectedFill
                                                : tokens.textPrimary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: IeumSpace.m),
                          VoxelAvatarCategoryRow(
                            selected: _category,
                            categoryLabels: categoryLabels,
                            onSelect: (cat) => setState(() => _category = cat),
                          ),
                          const SizedBox(height: IeumSpace.m),
                        ],
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: IeumSpace.m),
                    sliver: buildCosmeticSliverGrid(
                      category: _category,
                      layers: profile.avatarConfig.layers,
                      skin: selectedSkin,
                      itemLabelResolver: l10n.avatarItemLabel,
                      onChanged: (layers) {
                        controller.updateAvatarLayers(layers);
                        setState(
                          () => _previewState = IeumCharacterState.tryOn,
                        );
                      },
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.all(IeumSpace.m),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (_statusMessage != null) ...[
                            Text(
                              _statusMessage!,
                              textAlign: TextAlign.center,
                              style: textTheme.bodySmall?.copyWith(
                                color: tokens.successText,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: IeumSpace.s),
                          ],
                          Row(
                            children: [
                              Expanded(
                                flex: 1,
                                child: VoxelButton(
                                  label: 'Acak',
                                  variant: VoxelButtonVariant.surface,
                                  expand: true,
                                  onTap: () {
                                    const presets = AvatarConfig.allowedPresets;
                                    final nextPreset = presets[
                                        _random.nextInt(presets.length)];
                                    final nextSkin = skinTones[
                                        _random.nextInt(skinTones.length)];
                                    controller.selectPreset(nextPreset);
                                    controller.setSkinTone(nextSkin.$1);
                                    setState(
                                      () => _previewState =
                                          IeumCharacterState.cheer,
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(width: IeumSpace.s),
                              Expanded(
                                flex: 2,
                                child: VoxelButton(
                                  label: l10n.saveProfile,
                                  variant: VoxelButtonVariant.primary,
                                  expand: true,
                                  isLoading: _saving,
                                  onTap: () => _saveProfile(l10n),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
