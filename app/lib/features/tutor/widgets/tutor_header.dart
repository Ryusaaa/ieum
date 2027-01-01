import 'package:flutter/material.dart';
import 'package:ieum_app/core/l10n/ieum_l10n.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';
import 'package:ieum_app/features/avatar/avatar_state.dart';
import 'package:ieum_app/features/avatar/voxel_tutor.dart';

class TutorHeader extends StatelessWidget {
  const TutorHeader({
    super.key,
    required this.l10n,
    required this.statusText,
    required this.characterState,
    required this.amplitude,
    required this.isVoiceMode,
    required this.onBack,
    required this.onWakeTutor,
    required this.onOpenSettings,
    required this.onToggleMode,
  });

  static const double _avatarSize = 36;
  static const double _touchTarget = 48;
  static const double _modeButtonHeight = 44;
  static const double _iconSize = 20;

  final IeumL10n l10n;
  final String statusText;
  final IeumCharacterState characterState;
  final double amplitude;
  final bool isVoiceMode;
  final VoidCallback onBack;
  final VoidCallback onWakeTutor;
  final VoidCallback onOpenSettings;
  final VoidCallback onToggleMode;

  @override
  Widget build(BuildContext context) {
    final tokens = context.ieumTokens;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: IeumSpace.s,
        vertical: IeumSpace.sPlus,
      ),
      decoration: BoxDecoration(
        color: tokens.background,
        border: Border(
          bottom: BorderSide(
            color: tokens.border,
            width: IeumElevation.subtle,
          ),
        ),
      ),
      child: Row(
        children: [
          Semantics(
            button: true,
            label: l10n.tutorBackLabel,
            child: InkWell(
              onTap: onBack,
              borderRadius: BorderRadius.circular(IeumRadius.s),
              child: SizedBox(
                width: _touchTarget,
                height: _touchTarget,
                child: Icon(
                  Icons.chevron_left_rounded,
                  color: tokens.textPrimary,
                  size: _iconSize,
                ),
              ),
            ),
          ),
          VoxelTutor(
            size: _avatarSize,
            state: characterState,
            amplitude: amplitude,
            onTap: onWakeTutor,
          ),
          const SizedBox(width: IeumSpace.s),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.tutorTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleSmall?.copyWith(
                    color: tokens.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  statusText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelSmall?.copyWith(
                    color: tokens.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Semantics(
            button: true,
            label: l10n.tutorSettingsLabel,
            child: InkWell(
              onTap: onOpenSettings,
              borderRadius: BorderRadius.circular(IeumRadius.s),
              child: SizedBox(
                width: _touchTarget,
                height: _touchTarget,
                child: Icon(
                  Icons.more_horiz_rounded,
                  color: tokens.textPrimary,
                  size: _iconSize,
                ),
              ),
            ),
          ),
          const SizedBox(width: IeumSpace.xxs),
          Material(
            color: tokens.surfaceMuted,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(IeumRadius.m),
              side: BorderSide(color: tokens.border),
            ),
            child: InkWell(
              onTap: onToggleMode,
              borderRadius: BorderRadius.circular(IeumRadius.m),
              child: Container(
                height: _modeButtonHeight,
                padding: const EdgeInsets.symmetric(
                  horizontal: IeumSpace.mMinus,
                ),
                alignment: Alignment.center,
                child: Text(
                  isVoiceMode
                      ? l10n.tutorModeChatLabel
                      : l10n.tutorModeVoiceLabel,
                  style: textTheme.labelMedium?.copyWith(
                    color: tokens.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
