import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ieum_app/assets/asset_catalog.dart';
import 'package:ieum_app/core/feedback/feedback_service.dart';
import 'package:ieum_app/core/feedback/korean_speech_normalizer.dart';
import 'package:ieum_app/core/feedback/voice_service.dart';
import 'package:ieum_app/core/l10n/ieum_l10n.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';
import 'package:ieum_app/core/widgets/animated_voxel_icon.dart';
import 'package:ieum_app/core/widgets/ieum_bottom_nav.dart';
import 'package:ieum_app/core/widgets/ieum_connecting_progress.dart';
import 'package:ieum_app/core/widgets/ieum_formatted_text.dart';
import 'package:ieum_app/core/widgets/ieum_sheet.dart';
import 'package:ieum_app/core/widgets/pressable_block.dart';
import 'package:ieum_app/core/widgets/stagger_in.dart';
import 'package:ieum_app/core/widgets/voxel_button.dart';
import 'package:ieum_app/domain/study_streak.dart';
import 'package:ieum_app/features/avatar/avatar_state.dart';
import 'package:ieum_app/features/avatar/voxel_tutor.dart';
import 'package:ieum_app/features/quests/daily_quest_controller.dart';
import 'package:ieum_app/features/settings/settings_controller.dart';
import 'package:ieum_app/features/tutor/voice/signal_orb.dart';
import 'package:ieum_app/features/tutor/voice/signal_orb_painter.dart';
import 'package:ieum_app/features/tutor/voice/transcript_panel.dart';
import 'package:ieum_app/features/tutor/voice/voice_session_controller.dart';
import 'package:ieum_app/routing/app_router.dart';
import 'package:ieum_app/state/progress_store.dart';
import 'package:ieum_app/state/session_controller.dart';
import 'package:ieum_app/state/tutor_controller.dart';

class TutorChatScreen extends ConsumerStatefulWidget {
  const TutorChatScreen({super.key});

  @override
  ConsumerState<TutorChatScreen> createState() => _TutorChatScreenState();
}

class _TutorChatScreenState extends ConsumerState<TutorChatScreen> {
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late final VoiceOverService _voiceOver;
  late final SpeechCaptureService _speechCapture;
  late final VoiceSessionController _voiceSession;
  Timer? _sleepTimer;
  String? _checkingTarget;
  bool _isSubmitting = false;
  bool _isVoiceActive = false;
  bool _isVoiceConversationMode = false;
  int _lastAutoSpokenIndex = -1;

  @override
  void initState() {
    super.initState();
    _voiceOver = ref.read(voiceOverProvider);
    _speechCapture = ref.read(speechCaptureProvider);
    _voiceSession = ref.read(voiceSessionControllerProvider.notifier);
    if (_voiceOver is TtsVoiceOverService) {
      _voiceOver.isSpeaking.addListener(_onTtsSpeakingChanged);
    }
    Future<void>(() {
      if (mounted) {
        _resetSleepTimer();
      }
    });
  }

  void _onTtsSpeakingChanged() {
    if (!mounted || _voiceOver is! TtsVoiceOverService) {
      return;
    }
    final speaking = _voiceOver.isSpeaking.value;
    if (_isVoiceActive != speaking) {
      setState(() => _isVoiceActive = speaking);
    }
    if (!speaking) {
      ref.read(tutorProvider.notifier).setTalkingAmplitude(0);
    }
  }

  void _silenceAudio() {
    unawaited(_voiceOver.stop());
    unawaited(_speechCapture.stopListening());
    unawaited(_voiceSession.stopAll());
  }

  void _switchMode(bool voiceMode) {
    if (_isVoiceConversationMode == voiceMode) {
      return;
    }
    _silenceAudio();
    setState(() => _isVoiceConversationMode = voiceMode);
  }

  Future<void> _stopVoiceOver() async {
    if (mounted && _isVoiceActive) {
      setState(() => _isVoiceActive = false);
    }
    await _voiceOver.stop();
    if (mounted) {
      ref.read(tutorProvider.notifier).setTalkingAmplitude(0);
    }
  }

  @override
  void deactivate() {
    _silenceAudio();
    super.deactivate();
  }

  @override
  void dispose() {
    _sleepTimer?.cancel();
    if (_voiceOver is TtsVoiceOverService) {
      _voiceOver.isSpeaking.removeListener(_onTtsSpeakingChanged);
    }
    _silenceAudio();
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) {
        return;
      }
      _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
    });
  }

  void _resetSleepTimer() {
    _sleepTimer?.cancel();
    ref.read(tutorProvider.notifier).wakeUp();
    _sleepTimer = Timer(const Duration(seconds: 30), () {
      if (mounted) {
        ref.read(tutorProvider.notifier).markSleep();
      }
    });
  }

  Future<void> _submit([String? overrideText]) async {
    _resetSleepTimer();
    final text = (overrideText ?? _inputController.text).trim();
    if (text.isEmpty || _isSubmitting || ref.read(tutorProvider).isStreaming) {
      return;
    }
    _isSubmitting = true;
    unawaited(_stopVoiceOver());
    if (overrideText == null) {
      _inputController.clear();
    }
    _scrollToBottom();
    final previousCount = ref.read(tutorProvider).messages.length;
    try {
      await ref.read(tutorProvider.notifier).sendMessage(text);
      ref.read(dailyQuestProvider.notifier).increment(DailyQuestKind.tutorChat);
      ref.read(profileProvider.notifier).recordStudySession();
      ref.read(studyActivityProvider.notifier).recordActivity(
            kind: StudyActivityKind.tutor,
            correct: true,
            completedSession: true,
          );
      if (!mounted) {
        return;
      }
      _scrollToBottom();
      final state = ref.read(tutorProvider);
      final lastIndex = state.messages.length - 1;
      if (ref.read(settingsProvider).voiceOverEnabled &&
          state.messages.length > previousCount &&
          lastIndex >= 0 &&
          !state.messages[lastIndex].isUser &&
          lastIndex != _lastAutoSpokenIndex) {
        final preview = KoreanSpeechNormalizer.extractKoreanPreview(
          state.messages[lastIndex].text,
        );
        if (preview.isNotEmpty) {
          _lastAutoSpokenIndex = lastIndex;
          unawaited(_speakMessage(preview));
        }
      }
    } finally {
      _isSubmitting = false;
    }
  }

  Future<void> _toggleMic({String? pronunciationTarget}) async {
    _resetSleepTimer();
    final notifier = ref.read(tutorProvider.notifier);
    final current = ref.read(tutorProvider);
    final lang = ref.read(profileProvider).preferredLanguage;
    final l10n = IeumL10n.of(lang);

    if (current.isListening) {
      IeumFeedback.play(FeedbackType.micOff);
      await ref.read(speechCaptureProvider).stopListening();
      notifier.setListening(false);
      if (_checkingTarget != null) {
        final target = _checkingTarget!;
        _checkingTarget = null;
        notifier.recordPronunciationFeedback(
          target: target,
          recognized: _inputController.text,
          language: lang,
        );
        _inputController.clear();
        _scrollToBottom();
      }
      return;
    }

    _checkingTarget = pronunciationTarget;
    await _stopVoiceOver();
    if (!mounted) {
      return;
    }
    IeumFeedback.play(FeedbackType.micOn);
    notifier.setListening(true, amplitude: 0.5);
    final started = await ref.read(speechCaptureProvider).startListening(
      onResult: (words) {
        if (mounted && words.isNotEmpty) {
          _inputController.text = words;
        }
      },
      onSoundLevel: (lvl) {
        if (mounted) {
          notifier.setListening(true, amplitude: lvl);
        }
      },
    );
    if (!started && mounted) {
      _checkingTarget = null;
      notifier.setListening(false);
      notifier.setNotice(l10n.tutorMicUnavailable);
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(
          content: Text(l10n.tutorMicUnavailable),
          backgroundColor: IeumColors.clayDark,
        ),
      );
    }
  }

  Future<void> _speakMessage(String text, {double rate = 1.0}) async {
    await _voiceOver.stop();
    if (!mounted) {
      return;
    }
    final notifier = ref.read(tutorProvider.notifier);
    setState(() => _isVoiceActive = true);
    notifier.setTalkingAmplitude(0.8);
    await _voiceOver.speakKorean(text, rate: rate);
    if (mounted && _voiceOver is! TtsVoiceOverService) {
      setState(() => _isVoiceActive = false);
      notifier.setTalkingAmplitude(0);
    }
  }

  void _openSandboxSheet(IeumL10n l10n, TextTheme textTheme) {
    final initial = ref.read(tutorProvider).sandbox;
    var focus = initial.focusSkill;
    var style = initial.teachingStyle;
    var mock = initial.useSandboxMock;
    final customCtrl = TextEditingController(text: initial.customPrompt);

    showIeumSheet<void>(
      context: context,
      builder: (sheetContext) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final tokens = sheetContext.ieumTokens;
          const skills = [
            'general',
            'reading',
            'listening',
            'writing',
            'speaking',
            'grammar',
          ];
          const styles = ['gentle', 'structured', 'exam_coach'];
          return Padding(
            padding: const EdgeInsets.all(IeumSpace.m),
            child: ListView(
              children: [
                Text(l10n.tutorSandboxTitle, style: textTheme.titleMedium),
                const SizedBox(height: IeumSpace.s),
                Container(
                  padding: const EdgeInsets.all(IeumSpace.sPlus),
                  decoration: BoxDecoration(
                    color: tokens.surfaceMuted,
                    borderRadius: BorderRadius.circular(IeumRadius.m),
                    border: Border.all(color: tokens.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.tutorScopeTitle,
                        style: textTheme.labelMedium?.copyWith(
                          color: tokens.textPrimary,
                        ),
                      ),
                      const SizedBox(height: IeumSpace.xxs),
                      Text(l10n.tutorScopeBody, style: textTheme.bodySmall),
                    ],
                  ),
                ),
                const SizedBox(height: IeumSpace.m),
                Text(l10n.tutorSandboxFocusLabel, style: textTheme.bodySmall),
                const SizedBox(height: IeumSpace.xs),
                Wrap(
                  spacing: IeumSpace.xs,
                  runSpacing: IeumSpace.xs,
                  children: skills.map((s) {
                    final active = focus == s;
                    return PressableBlock(
                      onTap: () => setSheetState(() => focus = s),
                      backgroundColor:
                          active ? tokens.secondaryAction : tokens.surfaceMuted,
                      borderColor:
                          active ? tokens.secondaryActionBorder : tokens.border,
                      borderRadius: IeumRadius.pill,
                      padding: const EdgeInsets.symmetric(
                        horizontal: IeumSpace.m,
                        vertical: IeumSpace.xs,
                      ),
                      child: Text(
                        l10n.tutorSkillLabel(s),
                        style: TextStyle(
                          fontSize: IeumTypography.captionSize,
                          fontWeight: FontWeight.w700,
                          color: active
                              ? tokens.onSecondaryAction
                              : tokens.textPrimary,
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: IeumSpace.s),
                Text(l10n.tutorSandboxStyleLabel, style: textTheme.bodySmall),
                const SizedBox(height: IeumSpace.xs),
                Wrap(
                  spacing: IeumSpace.xs,
                  runSpacing: IeumSpace.xs,
                  children: styles.map((st) {
                    final active = style == st;
                    return PressableBlock(
                      onTap: () => setSheetState(() => style = st),
                      backgroundColor:
                          active ? tokens.badgeAccent : tokens.surfaceMuted,
                      borderColor:
                          active ? tokens.badgeAccentBorder : tokens.border,
                      borderRadius: IeumRadius.pill,
                      padding: const EdgeInsets.symmetric(
                        horizontal: IeumSpace.m,
                        vertical: IeumSpace.xs,
                      ),
                      child: Text(
                        l10n.tutorStyleLabel(st),
                        style: TextStyle(
                          fontSize: IeumTypography.captionSize,
                          fontWeight: FontWeight.w700,
                          color: active
                              ? tokens.onBadgeAccent
                              : tokens.textPrimary,
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: IeumSpace.s),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    'Backend Sandbox Preview',
                    style: textTheme.bodySmall,
                  ),
                  value: mock,
                  onChanged: (v) => setSheetState(() => mock = v),
                ),
                TextField(
                  controller: customCtrl,
                  decoration: InputDecoration(
                    hintText: l10n.tutorSandboxCustomHint,
                    filled: true,
                    fillColor: tokens.surfaceMuted,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(IeumRadius.s),
                    ),
                  ),
                ),
                const SizedBox(height: IeumSpace.m),
                VoxelButton(
                  label: l10n.tutorSandboxApplyCta,
                  variant: VoxelButtonVariant.primary,
                  expand: true,
                  onTap: () async {
                    final next = initial.copyWith(
                      focusSkill: focus,
                      teachingStyle: style,
                      customPrompt: customCtrl.text.trim(),
                      useSandboxMock: mock,
                    );
                    await ref.read(tutorProvider.notifier).saveSandbox(next);
                    if (ctx.mounted) {
                      Navigator.of(ctx).pop();
                    }
                  },
                ),
                const SizedBox(height: IeumSpace.s),
                VoxelButton(
                  label: l10n.tutorResetChat,
                  variant: VoxelButtonVariant.surface,
                  expand: true,
                  onTap: () {
                    unawaited(_stopVoiceOver());
                    _lastAutoSpokenIndex = -1;
                    ref.read(tutorProvider.notifier).clearConversation();
                    Navigator.of(ctx).pop();
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.ieumTokens;
    final profile = ref.watch(profileProvider);
    final tutorState = ref.watch(tutorProvider);
    final voiceService = ref.read(voiceOverProvider);
    final koreanTtsReady = voiceService is! TtsVoiceOverService ||
        voiceService.diagnostics.value.koreanAvailable;
    final l10n = IeumL10n.of(profile.preferredLanguage);
    final textTheme = Theme.of(context).textTheme;

    if (tutorState.isStreaming) {
      _scrollToBottom();
    }

    return PopScope(
      onPopInvokedWithResult: (_, __) => _silenceAudio(),
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              _buildHeaderBar(
                tokens,
                tutorState,
                profile.targetTopikLevel,
                l10n,
                textTheme,
              ),
              _buildModeBar(tokens, l10n),
              if (!koreanTtsReady)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    IeumSpace.m,
                    IeumSpace.s,
                    IeumSpace.m,
                    0,
                  ),
                  child: _buildWarningBanner(
                    tokens,
                    l10n.ttsCheckMissing,
                    textTheme,
                  ),
                ),
              if (_isVoiceConversationMode)
                Expanded(
                  child: _buildVoiceConversationBody(
                    tokens,
                    tutorState,
                    l10n,
                    textTheme,
                  ),
                )
              else ...[
                if (!tutorState.isLiveMode || tutorState.statusNotice != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      IeumSpace.m,
                      IeumSpace.s,
                      IeumSpace.m,
                      0,
                    ),
                    child:
                        _buildModeBanner(tokens, tutorState, l10n, textTheme),
                  ),
                Expanded(
                  child: tutorState.messages.isEmpty
                      ? _buildEmptyHero(tokens, tutorState, l10n, textTheme)
                      : ListView.builder(
                          controller: _scrollController,
                          padding: const EdgeInsets.fromLTRB(
                            IeumSpace.m,
                            IeumSpace.s,
                            IeumSpace.m,
                            IeumSpace.xs,
                          ),
                          itemCount: tutorState.messages.length,
                          itemBuilder: (_, idx) {
                            final isLast =
                                idx == tutorState.messages.length - 1;
                            return _buildBubble(
                              tokens,
                              tutorState.messages[idx],
                              isStreamingTail: isLast && tutorState.isStreaming,
                              l10n: l10n,
                              textTheme: textTheme,
                            );
                          },
                        ),
                ),
                if (!tutorState.isStreaming)
                  _buildQuickReplies(tokens, l10n, textTheme),
                if (tutorState.canRetry)
                  Padding(
                    padding: const EdgeInsets.only(bottom: IeumSpace.s),
                    child: PressableBlock(
                      onTap: () => ref.read(tutorProvider.notifier).retryLast(),
                      backgroundColor: tokens.primaryAction,
                      borderColor: tokens.primaryActionBorder,
                      padding: const EdgeInsets.symmetric(
                        horizontal: IeumSpace.m,
                        vertical: IeumSpace.s,
                      ),
                      child: Text(
                        l10n.nextButton,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: tokens.onPrimaryAction,
                        ),
                      ),
                    ),
                  ),
                _buildComposer(tokens, tutorState, l10n),
              ],
            ],
          ),
        ),
        bottomNavigationBar: IeumBottomNav(
          currentIndex: 3,
          l10n: l10n,
          onBeforeNavigate: _silenceAudio,
        ),
      ),
    );
  }

  Widget _buildModeBar(IeumThemeTokens tokens, IeumL10n l10n) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        IeumSpace.m,
        IeumSpace.s,
        IeumSpace.m,
        0,
      ),
      child: Row(
        children: [
          Expanded(
            child: PressableBlock(
              onTap: () => _switchMode(false),
              backgroundColor: !_isVoiceConversationMode
                  ? tokens.selectedFill
                  : tokens.surface,
              borderColor: !_isVoiceConversationMode
                  ? tokens.selectedBorder
                  : tokens.border,
              borderRadius: IeumRadius.s,
              padding: const EdgeInsets.symmetric(vertical: IeumSpace.s),
              child: Center(
                child: Text(
                  l10n.tutorModeChatLabel,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: !_isVoiceConversationMode
                        ? tokens.onSelectedFill
                        : tokens.textPrimary,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: IeumSpace.s),
          Expanded(
            child: PressableBlock(
              onTap: () => _switchMode(true),
              backgroundColor: _isVoiceConversationMode
                  ? tokens.selectedFill
                  : tokens.surface,
              borderColor: _isVoiceConversationMode
                  ? tokens.selectedBorder
                  : tokens.border,
              borderRadius: IeumRadius.s,
              padding: const EdgeInsets.symmetric(vertical: IeumSpace.s),
              child: Center(
                child: Text(
                  l10n.tutorModeVoiceLabel,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: _isVoiceConversationMode
                        ? tokens.onSelectedFill
                        : tokens.textPrimary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderBar(
    IeumThemeTokens tokens,
    TutorState tutorState,
    int targetTopikLevel,
    IeumL10n l10n,
    TextTheme textTheme,
  ) {
    final statusText = switch (tutorState.characterState) {
      IeumCharacterState.listen => l10n.tutorListening,
      IeumCharacterState.think || IeumCharacterState.talk => l10n.tutorTyping,
      IeumCharacterState.sleep => l10n.tutorSleeping,
      _ => tutorState.isLiveMode
          ? l10n.tutorStatusOnline(targetTopikLevel)
          : l10n.tutorStatusOffline,
    };
    final dotColor = tutorState.characterState == IeumCharacterState.sleep
        ? tokens.badgeAccent
        : tutorState.isLiveMode
            ? tokens.successFill
            : tokens.border;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: IeumSpace.m,
        vertical: IeumSpace.sPlus,
      ),
      decoration: BoxDecoration(
        color: tokens.surface,
        border: Border(
          bottom: BorderSide(
            color: tokens.border,
            width: tokens.cardBorderWidth,
          ),
        ),
      ),
      child: Row(
        children: [
          PressableBlock(
            onTap: () {
              _silenceAudio();
              IeumFeedback.play(FeedbackType.tap);
              context.go(IeumRoutes.home);
            },
            backgroundColor: tokens.surfaceMuted,
            borderColor: tokens.border,
            borderRadius: IeumRadius.s,
            padding: const EdgeInsets.all(IeumSpace.s),
            child: Icon(Icons.arrow_back, color: tokens.textPrimary, size: 18),
          ),
          const SizedBox(width: IeumSpace.s),
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                padding: const EdgeInsets.all(IeumSpace.xxs),
                decoration: BoxDecoration(
                  color: tokens.surfaceMuted,
                  borderRadius: BorderRadius.circular(IeumRadius.s),
                  border: Border.all(color: tokens.border),
                ),
                child: VoxelTutor(
                  size: 40,
                  state: tutorState.characterState,
                  amplitude: tutorState.amplitude,
                  onTap: _resetSleepTimer,
                ),
              ),
              Positioned(
                right: -IeumSpace.xxs,
                bottom: -IeumSpace.xxs,
                child: Container(
                  width: IeumSpace.sPlus,
                  height: IeumSpace.sPlus,
                  decoration: BoxDecoration(
                    color: dotColor,
                    borderRadius: BorderRadius.circular(IeumRadius.pill),
                    border: Border.all(color: tokens.surface),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: IeumSpace.sPlus),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.tutorTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleSmall?.copyWith(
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
          const SizedBox(width: IeumSpace.s),
          PressableBlock(
            onTap: () => _openSandboxSheet(l10n, textTheme),
            backgroundColor: tokens.surfaceMuted,
            borderColor: tokens.border,
            shadowColor: tokens.border,
            borderRadius: IeumRadius.s,
            shadowDepth: IeumElevation.subtle,
            padding: const EdgeInsets.symmetric(
              horizontal: IeumSpace.sPlus,
              vertical: IeumSpace.xsPlus,
            ),
            semanticLabel: l10n.tutorSandboxTitle,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.tune_rounded,
                  color: tokens.textPrimary,
                  size: 18,
                ),
                const SizedBox(width: IeumSpace.xs),
                ExcludeSemantics(
                  child: Text(
                    l10n.tutorSandboxShortLabel,
                    style: TextStyle(
                      fontSize: IeumTypography.captionSize,
                      fontWeight: FontWeight.w700,
                      color: tokens.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWarningBanner(
    IeumThemeTokens tokens,
    String message,
    TextTheme textTheme,
  ) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: IeumSpace.xs),
      padding: const EdgeInsets.symmetric(
        horizontal: IeumSpace.m,
        vertical: IeumSpace.xsPlus,
      ),
      decoration: BoxDecoration(
        color: tokens.surface,
        borderRadius: BorderRadius.circular(IeumRadius.s),
        border: Border.all(color: tokens.dangerFill),
      ),
      child: Text(
        message,
        style: textTheme.bodySmall?.copyWith(
          color: tokens.dangerText,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildModeBanner(
    IeumThemeTokens tokens,
    TutorState tutorState,
    IeumL10n l10n,
    TextTheme textTheme,
  ) {
    final text = tutorState.statusNotice ?? l10n.tutorOfflineNotice;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: IeumSpace.xs),
      padding: const EdgeInsets.symmetric(
        horizontal: IeumSpace.m,
        vertical: IeumSpace.xsPlus,
      ),
      decoration: BoxDecoration(
        color: tokens.surface,
        borderRadius: BorderRadius.circular(IeumRadius.s),
        border: Border.all(color: tokens.border),
      ),
      child: Text(
        text,
        style: textTheme.bodySmall?.copyWith(
          color: tokens.textPrimary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildEmptyHero(
    IeumThemeTokens tokens,
    TutorState tutorState,
    IeumL10n l10n,
    TextTheme textTheme,
  ) {
    final starters = l10n.tutorStarterPrompts;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(IeumSpace.m),
      child: Column(
        children: [
          const SizedBox(height: IeumSpace.s),
          Container(
            padding: const EdgeInsets.all(IeumSpace.m),
            decoration: BoxDecoration(
              color: tokens.surface,
              borderRadius: BorderRadius.circular(IeumRadius.l),
              border: Border.all(
                color: tokens.border,
                width: tokens.cardBorderWidth,
              ),
              boxShadow: IeumShadows.blockLip(
                color: tokens.border,
                depth: IeumElevation.raised,
              ),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _dot(tokens.primaryAction),
                    const SizedBox(width: IeumSpace.xs),
                    _dot(tokens.badgeAccent),
                    const SizedBox(width: IeumSpace.xs),
                    _dot(tokens.successFill),
                  ],
                ),
                const SizedBox(height: IeumSpace.s),
                VoxelTutor(
                  size: 88,
                  state: tutorState.characterState,
                  amplitude: tutorState.amplitude,
                  onTap: _resetSleepTimer,
                ),
                const SizedBox(height: IeumSpace.s),
                Text(
                  l10n.tutorWelcomeTitle,
                  textAlign: TextAlign.center,
                  style: textTheme.titleMedium,
                ),
                const SizedBox(height: IeumSpace.xs),
                Text(
                  l10n.tutorWelcomeSubtitle,
                  textAlign: TextAlign.center,
                  style: textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(height: IeumSpace.m),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: starters.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: IeumSpace.s,
              crossAxisSpacing: IeumSpace.s,
              childAspectRatio: 2.2,
            ),
            itemBuilder: (_, idx) {
              return StaggerIn(
                index: idx,
                child: PressableBlock(
                  onTap: () => _submit(starters[idx]),
                  backgroundColor: tokens.surface,
                  borderColor: tokens.border,
                  shadowColor: tokens.border,
                  shadowDepth: IeumElevation.subtle,
                  borderRadius: IeumRadius.m,
                  padding: const EdgeInsets.all(IeumSpace.sPlus),
                  child: Center(
                    child: Text(
                      starters[idx],
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(
                        color: tokens.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _dot(Color color) {
    return Container(
      width: IeumSpace.s,
      height: IeumSpace.s,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(IeumRadius.xs),
      ),
    );
  }

  Widget _buildBubble(
    IeumThemeTokens tokens,
    TutorMessage msg, {
    required bool isStreamingTail,
    required IeumL10n l10n,
    required TextTheme textTheme,
  }) {
    final isUser = msg.isUser;
    final isWaitingFirstToken = isStreamingTail && msg.text.isEmpty;
    final displayText = isStreamingTail
        ? '${msg.text} ▍'
        : (msg.text.isEmpty ? '...' : msg.text);
    final koreanTarget =
        isUser ? '' : KoreanSpeechNormalizer.extractKoreanPreview(msg.text);

    final maxBubbleWidth =
        (MediaQuery.sizeOf(context).width * 0.80).clamp(260.0, 420.0);
    final bubbleRadius = BorderRadius.only(
      topLeft: Radius.circular(isUser ? IeumRadius.m : IeumRadius.xs),
      topRight: Radius.circular(isUser ? IeumRadius.xs : IeumRadius.m),
      bottomLeft: const Radius.circular(IeumRadius.m),
      bottomRight: const Radius.circular(IeumRadius.m),
    );

    final bubble = Container(
      padding: const EdgeInsets.all(IeumSpace.m),
      constraints: BoxConstraints(maxWidth: maxBubbleWidth),
      decoration: BoxDecoration(
        color: isUser ? tokens.secondaryAction : tokens.surface,
        borderRadius: bubbleRadius,
        border: Border.all(
          color: isUser ? tokens.secondaryActionBorder : tokens.border,
          width: tokens.cardBorderWidth,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isUser) ...[
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.wordmark,
                  style: textTheme.labelSmall?.copyWith(
                    color: tokens.primaryAction,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: IeumSpace.xs),
                Text(
                  'Tutor',
                  style: textTheme.labelSmall?.copyWith(
                    color: tokens.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: IeumSpace.xs),
          ],
          if (isWaitingFirstToken) ...[
            Text(l10n.tutorTyping, style: textTheme.bodySmall),
            const SizedBox(height: IeumSpace.xs),
            const IeumConnectingProgress(value: 0.6, blocks: 4),
          ] else
            IeumFormattedText(
              text: displayText,
              style: textTheme.bodyMedium?.copyWith(
                color: isUser ? tokens.onSecondaryAction : tokens.textPrimary,
              ),
            ),
          if (!isUser && msg.feedbackNote != null) ...[
            const SizedBox(height: IeumSpace.s),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(IeumSpace.s),
              decoration: BoxDecoration(
                color: tokens.surfaceMuted,
                borderRadius: BorderRadius.circular(IeumRadius.s),
                border: Border.all(color: tokens.successBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.tutorFeedbackLabel,
                    style: textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: tokens.successText,
                    ),
                  ),
                  const SizedBox(height: IeumSpace.xxs),
                  IeumFormattedText(
                    text: msg.feedbackNote!,
                    style: textTheme.bodySmall?.copyWith(
                      color: tokens.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (!isUser && !isStreamingTail && msg.text.isNotEmpty) ...[
            const SizedBox(height: IeumSpace.s),
            Wrap(
              spacing: IeumSpace.xs,
              runSpacing: IeumSpace.xs,
              children: [
                PressableBlock(
                  onTap: () => _speakMessage(msg.text),
                  backgroundColor: tokens.secondaryAction,
                  borderColor: tokens.secondaryActionBorder,
                  borderRadius: IeumRadius.pill,
                  shadowDepth: IeumElevation.subtle,
                  padding: const EdgeInsets.symmetric(
                    horizontal: IeumSpace.m,
                    vertical: IeumSpace.xsPlus,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const AnimatedVoxelIcon(
                        assetId: 'ui.icon.speaker',
                        size: 18,
                        playing: false,
                      ),
                      const SizedBox(width: IeumSpace.xs),
                      Text(
                        l10n.replayVoice,
                        style: TextStyle(
                          fontSize: IeumTypography.captionSize,
                          fontWeight: FontWeight.w700,
                          color: tokens.onSecondaryAction,
                        ),
                      ),
                    ],
                  ),
                ),
                PressableBlock(
                  onTap: () => _speakMessage(msg.text, rate: 0.75),
                  backgroundColor: tokens.surfaceMuted,
                  borderColor: tokens.border,
                  borderRadius: IeumRadius.pill,
                  padding: const EdgeInsets.symmetric(
                    horizontal: IeumSpace.sPlus,
                    vertical: IeumSpace.xsPlus,
                  ),
                  child: Text(
                    l10n.tutorSlowVoice,
                    style: TextStyle(
                      fontSize: IeumTypography.captionSize,
                      fontWeight: FontWeight.w700,
                      color: tokens.textPrimary,
                    ),
                  ),
                ),
                if (_isVoiceActive)
                  PressableBlock(
                    onTap: _stopVoiceOver,
                    backgroundColor: tokens.dangerFill,
                    borderColor: tokens.dangerBorder,
                    borderRadius: IeumRadius.pill,
                    padding: const EdgeInsets.symmetric(
                      horizontal: IeumSpace.sPlus,
                      vertical: IeumSpace.xsPlus,
                    ),
                    child: Text(
                      l10n.stopVoice,
                      style: TextStyle(
                        fontSize: IeumTypography.captionSize,
                        fontWeight: FontWeight.w700,
                        color: tokens.onDangerFill,
                      ),
                    ),
                  ),
                if (koreanTarget.isNotEmpty)
                  PressableBlock(
                    onTap: () => _toggleMic(pronunciationTarget: koreanTarget),
                    backgroundColor: tokens.badgeAccent,
                    borderColor: tokens.badgeAccentBorder,
                    borderRadius: IeumRadius.pill,
                    padding: const EdgeInsets.symmetric(
                      horizontal: IeumSpace.sPlus,
                      vertical: IeumSpace.xsPlus,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const AnimatedVoxelIcon(
                          assetId: 'ui.icon.mic',
                          size: 16,
                          playing: false,
                        ),
                        const SizedBox(width: IeumSpace.xs),
                        Text(
                          l10n.tutorCheckPronunciation,
                          style: TextStyle(
                            fontSize: IeumTypography.captionSize,
                            fontWeight: FontWeight.w700,
                            color: tokens.onBadgeAccent,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );

    if (isUser) {
      return Padding(
        padding: const EdgeInsets.only(bottom: IeumSpace.s),
        child: Align(alignment: Alignment.centerRight, child: bubble),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: IeumSpace.s),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(IeumSpace.xxs),
            decoration: BoxDecoration(
              color: tokens.surface,
              borderRadius: BorderRadius.circular(IeumRadius.s),
              border: Border.all(color: tokens.border),
            ),
            child: Image.asset(
              AssetCatalog.resolve('world.learning_objects.tutor_chat_bubble'),
              width: 24,
              height: 24,
              cacheWidth: 64,
              cacheHeight: 64,
            ),
          ),
          const SizedBox(width: IeumSpace.xsPlus),
          Flexible(child: bubble),
        ],
      ),
    );
  }

  Widget _buildQuickReplies(
    IeumThemeTokens tokens,
    IeumL10n l10n,
    TextTheme textTheme,
  ) {
    final chips = l10n.quickReplies;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
        IeumSpace.m,
        IeumSpace.xs,
        IeumSpace.m,
        IeumSpace.xs,
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: List.generate(chips.length, (idx) {
            return Padding(
              padding: const EdgeInsets.only(right: IeumSpace.s),
              child: PressableBlock(
                onTap: () => _submit(chips[idx]),
                backgroundColor: tokens.surface,
                borderColor: tokens.border,
                borderRadius: IeumRadius.pill,
                padding: const EdgeInsets.symmetric(
                  horizontal: IeumSpace.m,
                  vertical: IeumSpace.xsPlus,
                ),
                child: Text(
                  chips[idx],
                  style: TextStyle(
                    fontSize: IeumTypography.captionSize,
                    fontWeight: FontWeight.w700,
                    color: tokens.textPrimary,
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildComposer(
    IeumThemeTokens tokens,
    TutorState tutorState,
    IeumL10n l10n,
  ) {
    return Container(
      margin: const EdgeInsets.fromLTRB(
        IeumSpace.m,
        IeumSpace.xs,
        IeumSpace.m,
        IeumSpace.s,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: IeumSpace.s,
        vertical: IeumSpace.xs,
      ),
      decoration: BoxDecoration(
        color: tokens.surface,
        borderRadius: BorderRadius.circular(IeumRadius.l),
        border: Border.all(
          color: tokens.border,
          width: tokens.cardBorderWidth,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          PressableBlock(
            onTap: () => _switchMode(true),
            backgroundColor: tokens.surfaceMuted,
            borderColor: tokens.border,
            borderRadius: IeumRadius.pill,
            padding: const EdgeInsets.all(IeumSpace.s),
            semanticLabel: l10n.tutorModeVoiceLabel,
            child: Icon(
              Icons.graphic_eq_rounded,
              color: tokens.textPrimary,
              size: 20,
            ),
          ),
          const SizedBox(width: IeumSpace.xs),
          PressableBlock(
            onTap: _toggleMic,
            backgroundColor: tutorState.isListening
                ? tokens.primaryAction
                : tokens.surfaceMuted,
            borderColor: tutorState.isListening
                ? tokens.primaryActionBorder
                : tokens.border,
            borderRadius: IeumRadius.pill,
            padding: const EdgeInsets.all(IeumSpace.s),
            semanticLabel: l10n.voiceOverToggleTitle,
            child: AnimatedVoxelIcon(
              assetId: 'ui.icon.mic',
              size: 22,
              playing: tutorState.isListening,
            ),
          ),
          const SizedBox(width: IeumSpace.s),
          Expanded(
            child: TextField(
              controller: _inputController,
              minLines: 1,
              maxLines: 4,
              onChanged: (_) => _resetSleepTimer(),
              onSubmitted: tutorState.isStreaming ? null : (_) => _submit(),
              decoration: InputDecoration(
                hintText: l10n.tutorPlaceholder,
                hintStyle: TextStyle(color: tokens.textSecondary),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: IeumSpace.xs,
                  vertical: IeumSpace.s,
                ),
              ),
            ),
          ),
          const SizedBox(width: IeumSpace.xs),
          PressableBlock(
            onTap: tutorState.isStreaming ? null : () => _submit(),
            backgroundColor: tokens.primaryAction,
            borderColor: tokens.primaryActionBorder,
            shadowColor: tokens.primaryActionBorder,
            shadowDepth: IeumElevation.subtle,
            borderRadius: IeumRadius.m,
            padding: const EdgeInsets.symmetric(
              horizontal: IeumSpace.m,
              vertical: IeumSpace.sPlus,
            ),
            child: Text(
              l10n.sendLabel,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: tokens.onPrimaryAction,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVoiceConversationBody(
    IeumThemeTokens tokens,
    TutorState tutorState,
    IeumL10n l10n,
    TextTheme textTheme,
  ) {
    final voiceState = ref.watch(voiceSessionControllerProvider);
    final (orbLabel, orbHint) = switch (voiceState.orbState) {
      OrbState.idle => (l10n.tutorOrbIdleLabel, l10n.tutorOrbIdleHint),
      OrbState.listening => (
          l10n.tutorOrbListeningLabel,
          l10n.tutorOrbListeningHint
        ),
      OrbState.thinking => (
          l10n.tutorOrbThinkingLabel,
          l10n.tutorOrbThinkingHint
        ),
      OrbState.speaking => (
          l10n.tutorOrbSpeakingLabel,
          l10n.tutorOrbSpeakingHint
        ),
      OrbState.paused => (l10n.tutorOrbPausedLabel, l10n.tutorOrbPausedHint),
      OrbState.offline => (l10n.tutorOrbOfflineLabel, l10n.tutorOrbOfflineHint),
    };

    return Container(
      margin: const EdgeInsets.only(top: IeumSpace.s),
      decoration: BoxDecoration(
        color: tokens.bannerBackground,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(IeumRadius.l),
        ),
      ),
      child: ListView(
        padding: const EdgeInsets.all(IeumSpace.m),
        children: [
          if (!voiceState.micNoticeAccepted) ...[
            Container(
              padding: const EdgeInsets.all(IeumSpace.sPlus),
              decoration: BoxDecoration(
                color: tokens.surface,
                borderRadius: BorderRadius.circular(IeumRadius.m),
                border: Border.all(color: tokens.border),
              ),
              child: Text(
                l10n.tutorVoiceMicNotice,
                style:
                    textTheme.bodySmall?.copyWith(color: tokens.textSecondary),
              ),
            ),
            const SizedBox(height: IeumSpace.m),
          ],
          if (voiceState.statusBanner.isNotEmpty) ...[
            _buildWarningBanner(
              tokens,
              voiceState.statusBanner == 'offline'
                  ? l10n.tutorVoiceOfflineFallback
                  : voiceState.statusBanner,
              textTheme,
            ),
            const SizedBox(height: IeumSpace.s),
          ],
          Center(
            child: SignalOrb(
              orbState: voiceState.orbState,
              level: _voiceSession.levelSource.level,
              stateLabel: orbLabel,
              hintLabel: orbHint,
              onDarkStage: true,
              onTap: () => _voiceSession.handleOrbTap(),
              child: VoxelTutor(
                size: 88,
                state: tutorState.characterState,
                amplitude: tutorState.amplitude,
              ),
            ),
          ),
          const SizedBox(height: IeumSpace.m),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: IeumSpace.s,
            runSpacing: IeumSpace.xs,
            children: [
              PressableBlock(
                onTap: () => voiceState.orbState == OrbState.paused
                    ? _voiceSession.handleOrbTap()
                    : _voiceSession.pause(),
                backgroundColor: tokens.surfaceMuted,
                borderColor: tokens.border,
                borderRadius: IeumRadius.s,
                padding: const EdgeInsets.symmetric(
                  horizontal: IeumSpace.m,
                  vertical: IeumSpace.xsPlus,
                ),
                child: Text(
                  voiceState.orbState == OrbState.paused
                      ? l10n.tutorVoiceResumeCta
                      : l10n.tutorVoicePauseCta,
                  style: textTheme.labelSmall?.copyWith(
                    color: tokens.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              PressableBlock(
                onTap: () => _voiceSession.toggleTranscript(),
                backgroundColor: voiceState.showTranscript
                    ? tokens.selectedFill
                    : tokens.surfaceMuted,
                borderColor: voiceState.showTranscript
                    ? tokens.selectedBorder
                    : tokens.border,
                borderRadius: IeumRadius.s,
                padding: const EdgeInsets.symmetric(
                  horizontal: IeumSpace.m,
                  vertical: IeumSpace.xsPlus,
                ),
                child: Text(
                  l10n.tutorVoiceTranscriptCta,
                  style: textTheme.labelSmall?.copyWith(
                    color: voiceState.showTranscript
                        ? tokens.onSelectedFill
                        : tokens.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              PressableBlock(
                onTap: () => _switchMode(false),
                backgroundColor: tokens.surfaceMuted,
                borderColor: tokens.border,
                borderRadius: IeumRadius.s,
                padding: const EdgeInsets.symmetric(
                  horizontal: IeumSpace.m,
                  vertical: IeumSpace.xsPlus,
                ),
                child: Text(
                  l10n.tutorModeChatLabel,
                  style: textTheme.labelSmall?.copyWith(
                    color: tokens.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          if (voiceState.showTranscript) ...[
            const SizedBox(height: IeumSpace.m),
            TranscriptPanel(
              messages: tutorState.messages,
              liveTranscript: voiceState.liveTranscript,
              lastCorrection: voiceState.lastCorrection,
              l10n: l10n,
              onReplayKorean: (text) => _speakMessage(
                KoreanSpeechNormalizer.extractKoreanPreview(text),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
