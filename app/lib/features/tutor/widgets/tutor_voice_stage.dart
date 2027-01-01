import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ieum_app/core/feedback/korean_speech_normalizer.dart';
import 'package:ieum_app/core/l10n/ieum_l10n.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';
import 'package:ieum_app/features/avatar/avatar_state.dart';
import 'package:ieum_app/features/avatar/voxel_tutor.dart';
import 'package:ieum_app/features/tutor/voice/signal_orb.dart';
import 'package:ieum_app/features/tutor/voice/signal_orb_painter.dart';
import 'package:ieum_app/features/tutor/voice/transcript_panel.dart';
import 'package:ieum_app/features/tutor/voice/voice_session_controller.dart';
import 'package:ieum_app/state/tutor_controller.dart';

class TutorVoiceStage extends ConsumerWidget {
  const TutorVoiceStage({
    super.key,
    required this.l10n,
    required this.characterState,
    required this.amplitude,
    required this.messages,
    required this.onReplayKorean,
  });

  static const double _orbCollapsedSize = 132;
  static const double _orbExpandedSize = 180;
  static const double _tutorCollapsedSize = 76;
  static const double _tutorExpandedSize = 96;
  static const double _buttonHeight = 48;

  final IeumL10n l10n;
  final IeumCharacterState characterState;
  final double amplitude;
  final List<TutorMessage> messages;
  final ValueChanged<String> onReplayKorean;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.ieumTokens;
    final textTheme = Theme.of(context).textTheme;
    final voiceState = ref.watch(voiceSessionControllerProvider);
    final voiceCtrl = ref.read(voiceSessionControllerProvider.notifier);

    final (orbLabel, orbHint) = switch (voiceState.orbState) {
      OrbState.idle => (l10n.tutorOrbIdleLabel, l10n.tutorOrbIdleHint),
      OrbState.listening => (
          l10n.tutorOrbListeningLabel,
          l10n.tutorOrbListeningHint,
        ),
      OrbState.thinking => (
          l10n.tutorOrbThinkingLabel,
          l10n.tutorOrbThinkingHint,
        ),
      OrbState.speaking => (
          l10n.tutorOrbSpeakingLabel,
          l10n.tutorOrbSpeakingHint,
        ),
      OrbState.paused => (l10n.tutorOrbPausedLabel, l10n.tutorOrbPausedHint),
      OrbState.offline => (l10n.tutorOrbOfflineLabel, l10n.tutorOrbOfflineHint),
    };

    final orbSize =
        voiceState.showTranscript ? _orbCollapsedSize : _orbExpandedSize;
    final tutorSize =
        voiceState.showTranscript ? _tutorCollapsedSize : _tutorExpandedSize;

    return Container(
      margin: const EdgeInsets.only(top: IeumSpace.s),
      decoration: BoxDecoration(
        color: tokens.bannerBackground,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(IeumRadius.l),
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(IeumSpace.m),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: (constraints.maxHeight - IeumSpace.xl)
                    .clamp(0, double.infinity),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Column(
                    children: [
                      if (!voiceState.micNoticeAccepted) ...[
                        Text(
                          l10n.tutorVoiceMicNotice,
                          textAlign: TextAlign.center,
                          style: textTheme.bodySmall?.copyWith(
                            color: tokens.onBannerAccent,
                          ),
                        ),
                        const SizedBox(height: IeumSpace.s),
                      ],
                      if (voiceState.statusBanner.isNotEmpty) ...[
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: IeumSpace.m,
                            vertical: IeumSpace.xsPlus,
                          ),
                          decoration: BoxDecoration(
                            color: tokens.surface,
                            borderRadius: BorderRadius.circular(IeumRadius.s),
                          ),
                          child: Text(
                            voiceState.statusBanner == 'offline'
                                ? l10n.tutorVoiceOfflineFallback
                                : voiceState.statusBanner,
                            style: textTheme.bodySmall?.copyWith(
                              color: tokens.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(height: IeumSpace.s),
                      ],
                      const SizedBox(height: IeumSpace.s),
                      SignalOrb(
                        orbState: voiceState.orbState,
                        level: voiceCtrl.levelSource.level,
                        stateLabel: orbLabel,
                        hintLabel: orbHint,
                        size: orbSize,
                        onDarkStage: true,
                        onTap: () => voiceCtrl.handleOrbTap(),
                        child: VoxelTutor(
                          size: tutorSize,
                          state: characterState,
                          amplitude: amplitude,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    children: [
                      const SizedBox(height: IeumSpace.m),
                      if (!voiceState.showTranscript &&
                          voiceState.liveTranscript.isNotEmpty) ...[
                        Text(
                          voiceState.liveTranscript,
                          textAlign: TextAlign.center,
                          style: textTheme.titleMedium?.copyWith(
                            color: tokens.onBannerPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: IeumSpace.m),
                      ],
                      if (voiceState.showTranscript) ...[
                        TranscriptPanel(
                          messages: messages,
                          liveTranscript: voiceState.liveTranscript,
                          lastCorrection: voiceState.lastCorrection,
                          l10n: l10n,
                          onReplayKorean: (text) => onReplayKorean(
                            KoreanSpeechNormalizer.extractKoreanPreview(text),
                          ),
                        ),
                        const SizedBox(height: IeumSpace.m),
                      ],
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () =>
                                  voiceState.orbState == OrbState.paused
                                      ? voiceCtrl.handleOrbTap()
                                      : voiceCtrl.pause(),
                              style: OutlinedButton.styleFrom(
                                minimumSize:
                                    const Size.fromHeight(_buttonHeight),
                                foregroundColor: tokens.onBannerPrimary,
                                side: BorderSide(color: tokens.onBannerPrimary),
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(IeumRadius.m),
                                ),
                              ),
                              child: Text(
                                voiceState.orbState == OrbState.paused
                                    ? l10n.tutorVoiceResumeCta
                                    : l10n.tutorVoicePauseCta,
                                style: textTheme.labelLarge?.copyWith(
                                  color: tokens.onBannerPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: IeumSpace.sPlus),
                          Expanded(
                            child: voiceState.showTranscript
                                ? FilledButton(
                                    onPressed: () =>
                                        voiceCtrl.toggleTranscript(),
                                    style: FilledButton.styleFrom(
                                      minimumSize:
                                          const Size.fromHeight(_buttonHeight),
                                      backgroundColor: tokens.surface,
                                      foregroundColor: tokens.textPrimary,
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(IeumRadius.m),
                                      ),
                                    ),
                                    child: Text(
                                      l10n.tutorVoiceTranscriptCta,
                                      style: textTheme.labelLarge?.copyWith(
                                        color: tokens.textPrimary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  )
                                : OutlinedButton(
                                    onPressed: () =>
                                        voiceCtrl.toggleTranscript(),
                                    style: OutlinedButton.styleFrom(
                                      minimumSize:
                                          const Size.fromHeight(_buttonHeight),
                                      foregroundColor: tokens.onBannerPrimary,
                                      side: BorderSide(
                                          color: tokens.onBannerPrimary),
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(IeumRadius.m),
                                      ),
                                    ),
                                    child: Text(
                                      l10n.tutorVoiceTranscriptCta,
                                      style: textTheme.labelLarge?.copyWith(
                                        color: tokens.onBannerPrimary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
