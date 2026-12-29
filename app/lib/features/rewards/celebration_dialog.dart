import 'package:flutter/material.dart';
import 'package:ieum_app/core/feedback/feedback_service.dart';
import 'package:ieum_app/core/l10n/ieum_l10n.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';
import 'package:ieum_app/core/widgets/animated_voxel_icon.dart';
import 'package:ieum_app/core/widgets/block_progress.dart';
import 'package:ieum_app/core/widgets/break_into_blocks_overlay.dart';
import 'package:ieum_app/core/widgets/count_up.dart';
import 'package:ieum_app/core/widgets/voxel_button.dart';
import 'package:ieum_app/features/avatar/avatar_state.dart';
import 'package:ieum_app/features/avatar/voxel_avatar.dart';
import 'package:ieum_app/models/profile_models.dart';

enum CelebrationKind { lessonComplete, levelUp, streakUp, rewardChest }

Future<void> showCelebrationMoment({
  required BuildContext context,
  required CelebrationKind kind,
  required UserProfile profile,
  required IeumL10n l10n,
  int gainedExp = 20,
  VoidCallback? onChestOpened,
}) {
  final sfx = switch (kind) {
    CelebrationKind.lessonComplete => FeedbackType.complete,
    CelebrationKind.levelUp => FeedbackType.levelUp,
    CelebrationKind.streakUp => FeedbackType.streak,
    CelebrationKind.rewardChest => FeedbackType.open,
  };
  IeumFeedback.play(sfx);

  return showDialog<void>(
    context: context,
    barrierColor: IeumColors.scrim,
    builder: (_) => CelebrationDialog(
      kind: kind,
      profile: profile,
      l10n: l10n,
      gainedExp: gainedExp,
      onChestOpened: onChestOpened,
    ),
  );
}

class CelebrationDialog extends StatefulWidget {
  const CelebrationDialog({
    super.key,
    required this.kind,
    required this.profile,
    required this.l10n,
    required this.gainedExp,
    this.onChestOpened,
  });

  final CelebrationKind kind;
  final UserProfile profile;
  final IeumL10n l10n;
  final int gainedExp;
  final VoidCallback? onChestOpened;

  @override
  State<CelebrationDialog> createState() => _CelebrationDialogState();
}

class _CelebrationDialogState extends State<CelebrationDialog> {
  bool _chestOpened = false;

  void _openChest() {
    if (_chestOpened) {
      return;
    }
    IeumFeedback.play(FeedbackType.chest);
    setState(() => _chestOpened = true);
    widget.onChestOpened?.call();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.ieumTokens;
    final textTheme = Theme.of(context).textTheme;
    final title = switch (widget.kind) {
      CelebrationKind.lessonComplete => widget.l10n.bigMomentLessonTitle,
      CelebrationKind.levelUp =>
        widget.l10n.bigMomentLevelTitle(widget.profile.stats.level),
      CelebrationKind.streakUp =>
        widget.l10n.bigMomentStreakTitle(widget.profile.stats.streakDays),
      CelebrationKind.rewardChest => widget.l10n.bigMomentChestTitle,
    };

    final charState = widget.kind == CelebrationKind.levelUp || _chestOpened
        ? IeumCharacterState.celebrate
        : IeumCharacterState.cheer;

    return Dialog(
      backgroundColor: IeumColors.transparent,
      insetPadding: const EdgeInsets.all(IeumSpace.l),
      child: BreakIntoBlocksOverlay(
        child: Container(
          padding: const EdgeInsets.all(IeumSpace.l),
          decoration: BoxDecoration(
            color: tokens.surface,
            borderRadius: BorderRadius.circular(IeumRadius.l),
            border: Border.all(
              color: tokens.border,
              width: IeumSpace.xxs,
            ),
            boxShadow: IeumShadows.modalDialog,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              VoxelAvatar(
                config: widget.profile.avatarConfig,
                size: 108,
                state: charState,
                useAnimatedSprite: true,
              ),
              const SizedBox(height: IeumSpace.s),
              Text(
                title,
                style: textTheme.headlineMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: IeumSpace.m),
              if (widget.kind == CelebrationKind.streakUp) _buildStreakTower(),
              if (widget.kind == CelebrationKind.rewardChest)
                _buildChestArea(tokens, textTheme)
              else
                CountUp(
                  value: widget.gainedExp,
                  prefix: '+',
                  suffix: ' EXP',
                  style: textTheme.titleMedium?.copyWith(
                    color: tokens.successText,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              const SizedBox(height: IeumSpace.l),
              VoxelButton(
                label: widget.l10n.nextButton,
                variant: VoxelButtonVariant.primary,
                expand: true,
                onTap: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStreakTower() {
    return const Column(
      children: [
        AnimatedVoxelIcon(
          assetId: 'ui.icon.flame',
          size: 48,
        ),
        SizedBox(height: IeumSpace.s),
        BlockProgress(
          value: 0.85,
          totalBlocks: 7,
          fillColor: IeumColors.ochre,
        ),
        SizedBox(height: IeumSpace.s),
      ],
    );
  }

  Widget _buildChestArea(IeumThemeTokens tokens, TextTheme textTheme) {
    return Column(
      children: [
        AnimatedVoxelIcon(
          assetId: 'world.reward_chest',
          size: 72,
          playing: _chestOpened,
        ),
        const SizedBox(height: IeumSpace.s),
        if (!_chestOpened)
          VoxelButton(
            label: widget.l10n.tapToOpenChest,
            variant: VoxelButtonVariant.secondary,
            feedbackType: FeedbackType.chest,
            onTap: _openChest,
          )
        else
          Text(
            widget.l10n.chestOpenedReward,
            style: textTheme.titleMedium?.copyWith(color: tokens.successText),
          ),
      ],
    );
  }
}
