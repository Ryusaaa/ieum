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
import 'package:ieum_app/core/widgets/ieum_sheet.dart';
import 'package:ieum_app/core/widgets/pressable_block.dart';
import 'package:ieum_app/core/widgets/stagger_in.dart';
import 'package:ieum_app/core/widgets/voxel_button.dart';
import 'package:ieum_app/features/avatar/avatar_state.dart';
import 'package:ieum_app/features/avatar/voxel_tutor.dart';
import 'package:ieum_app/features/quests/daily_quest_controller.dart';
import 'package:ieum_app/features/settings/settings_controller.dart';
import 'package:ieum_app/routing/app_router.dart';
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
  Timer? _sleepTimer;
  String? _checkingTarget;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _resetSleepTimer();
      }
    });
  }

  @override
  void dispose() {
    _sleepTimer?.cancel();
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
    final text = overrideText ?? _inputController.text;
    if (overrideText == null) {
      _inputController.clear();
    }
    _scrollToBottom();
    await ref.read(tutorProvider.notifier).sendMessage(text);
    ref.read(dailyQuestProvider.notifier).increment(DailyQuestKind.tutorChat);
    if (!mounted) {
      return;
    }
    _scrollToBottom();
    final state = ref.read(tutorProvider);
    if (ref.read(settingsProvider).voiceOverEnabled &&
        state.messages.isNotEmpty &&
        !state.messages.last.isUser) {
      _speakMessage(state.messages.last.text);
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
          backgroundColor: IeumColors.terracottaDark,
        ),
      );
    }
  }

  Future<void> _speakMessage(String text, {double rate = 1.0}) async {
    final notifier = ref.read(tutorProvider.notifier);
    notifier.setTalkingAmplitude(0.8);
    await ref.read(voiceOverProvider).speakKorean(text, rate: rate);
    if (mounted) {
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
      builder: (_) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          const skills = [
            'general',
            'reading',
            'listening',
            'writing',
            'speaking',
            'grammar'
          ];
          const styles = ['gentle', 'structured', 'exam_coach'];
          return Padding(
            padding: const EdgeInsets.all(IeumSpace.m),
            child: ListView(
              children: [
                Text(l10n.tutorSandboxTitle, style: textTheme.titleMedium),
                const SizedBox(height: IeumSpace.s),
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
                          active ? IeumColors.indigoDeep : IeumColors.cream,
                      borderColor:
                          active ? IeumColors.indigoRight : IeumColors.sand,
                      borderRadius: IeumRadius.pill,
                      padding: const EdgeInsets.symmetric(
                        horizontal: IeumSpace.m,
                        vertical: IeumSpace.xs,
                      ),
                      child: Text(
                        s,
                        style: TextStyle(
                          fontSize: IeumTypography.captionSize,
                          fontWeight: FontWeight.w700,
                          color:
                              active ? IeumColors.cream : IeumColors.indigoDeep,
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
                  children: styles.map((st) {
                    final active = style == st;
                    return PressableBlock(
                      onTap: () => setSheetState(() => style = st),
                      backgroundColor:
                          active ? IeumColors.gold : IeumColors.cream,
                      borderColor:
                          active ? IeumColors.goldDark : IeumColors.sand,
                      borderRadius: IeumRadius.pill,
                      padding: const EdgeInsets.symmetric(
                        horizontal: IeumSpace.m,
                        vertical: IeumSpace.xs,
                      ),
                      child: Text(
                        st,
                        style: const TextStyle(
                          fontSize: IeumTypography.captionSize,
                          fontWeight: FontWeight.w700,
                          color: IeumColors.indigoDeep,
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: IeumSpace.s),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('Backend Sandbox Preview',
                      style: textTheme.bodySmall),
                  value: mock,
                  onChanged: (v) => setSheetState(() => mock = v),
                ),
                TextField(
                  controller: customCtrl,
                  decoration: InputDecoration(
                    hintText: l10n.tutorSandboxCustomHint,
                    filled: true,
                    fillColor: IeumColors.cream,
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
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                IeumSpace.m,
                IeumSpace.m,
                IeumSpace.m,
                IeumSpace.s,
              ),
              child: _buildHeaderCard(tutorState, l10n, textTheme),
            ),
            if (!koreanTtsReady)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: IeumSpace.m),
                child: _buildWarningBanner(l10n.ttsCheckMissing, textTheme),
              ),
            if (!tutorState.isLiveMode || tutorState.statusNotice != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: IeumSpace.m),
                child: _buildModeBanner(tutorState, l10n, textTheme),
              ),
            Expanded(
              child: tutorState.messages.isEmpty
                  ? _buildEmptyHero(l10n, textTheme)
                  : ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(
                        horizontal: IeumSpace.m,
                        vertical: IeumSpace.xs,
                      ),
                      itemCount: tutorState.messages.length,
                      itemBuilder: (_, idx) {
                        final isLast = idx == tutorState.messages.length - 1;
                        return _buildBubble(
                          tutorState.messages[idx],
                          isStreamingTail: isLast && tutorState.isStreaming,
                          l10n: l10n,
                          textTheme: textTheme,
                        );
                      },
                    ),
            ),
            if (!tutorState.isStreaming) _buildQuickReplies(l10n, textTheme),
            if (tutorState.canRetry)
              Padding(
                padding: const EdgeInsets.only(bottom: IeumSpace.s),
                child: PressableBlock(
                  onTap: () => ref.read(tutorProvider.notifier).retryLast(),
                  backgroundColor: IeumColors.gold,
                  borderColor: IeumColors.goldDark,
                  padding: const EdgeInsets.symmetric(
                    horizontal: IeumSpace.m,
                    vertical: IeumSpace.s,
                  ),
                  child: Text(
                    l10n.nextButton,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: IeumColors.indigoDeep,
                    ),
                  ),
                ),
              ),
            _buildComposer(tutorState, l10n),
          ],
        ),
      ),
      bottomNavigationBar: IeumBottomNav(currentIndex: 3, l10n: l10n),
    );
  }

  Widget _buildWarningBanner(String message, TextTheme textTheme) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: IeumSpace.xs),
      padding: const EdgeInsets.symmetric(
        horizontal: IeumSpace.m,
        vertical: IeumSpace.xs + 2,
      ),
      decoration: BoxDecoration(
        color: IeumColors.terracotta.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(IeumRadius.s),
        border: Border.all(color: IeumColors.terracotta),
      ),
      child: Text(
        message,
        style: textTheme.bodySmall?.copyWith(
          color: IeumColors.terracottaDark,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildModeBanner(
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
        vertical: IeumSpace.xs + 2,
      ),
      decoration: BoxDecoration(
        color: IeumColors.gold.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(IeumRadius.s),
        border: Border.all(color: IeumColors.goldDark),
      ),
      child: Text(
        text,
        style: textTheme.bodySmall?.copyWith(
          color: IeumColors.indigoDeep,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildHeaderCard(
    TutorState tutorState,
    IeumL10n l10n,
    TextTheme textTheme,
  ) {
    final statusText = switch (tutorState.characterState) {
      IeumCharacterState.listen => l10n.tutorListening,
      IeumCharacterState.think || IeumCharacterState.talk => l10n.tutorTyping,
      IeumCharacterState.sleep => l10n.tutorSleeping,
      _ => tutorState.isLiveMode ? l10n.tutorModeLive : l10n.tutorModeOffline,
    };

    return Container(
      padding: const EdgeInsets.all(IeumSpace.m),
      decoration: BoxDecoration(
        color: IeumColors.indigoDeep,
        borderRadius: BorderRadius.circular(IeumRadius.l),
        boxShadow: const [
          BoxShadow(
            color: IeumColors.indigoRight,
            offset: Offset(0, 4),
            blurRadius: 0,
          ),
        ],
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () {
              IeumFeedback.play(FeedbackType.tap);
              context.go(IeumRoutes.home);
            },
            icon: const Icon(Icons.arrow_back, color: IeumColors.cream),
          ),
          VoxelTutor(
            size: 64,
            state: tutorState.characterState,
            amplitude: tutorState.amplitude,
            onTap: _resetSleepTimer,
          ),
          const SizedBox(width: IeumSpace.s),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.tutorTitle,
                  style: textTheme.titleMedium?.copyWith(
                    color: IeumColors.cream,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  statusText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(color: IeumColors.gold),
                ),
              ],
            ),
          ),
          PressableBlock(
            onTap: () => _openSandboxSheet(l10n, textTheme),
            backgroundColor: IeumColors.indigoLeft,
            borderColor: IeumColors.indigoTop,
            borderRadius: IeumRadius.s,
            shadowDepth: 2,
            padding: const EdgeInsets.all(IeumSpace.s),
            semanticLabel: l10n.tutorSandboxTitle,
            child: const Icon(
              Icons.tune_rounded,
              color: IeumColors.gold,
              size: 22,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyHero(IeumL10n l10n, TextTheme textTheme) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(
            AssetCatalog.resolve('world.learning_objects.tutor_chat_bubble'),
            width: 96,
            height: 96,
          ),
          const SizedBox(height: IeumSpace.s),
          Text(l10n.tutorSubtitleActive, style: textTheme.bodyMedium),
        ],
      ),
    );
  }

  Widget _buildBubble(
    TutorMessage msg, {
    required bool isStreamingTail,
    required IeumL10n l10n,
    required TextTheme textTheme,
  }) {
    final isUser = msg.isUser;
    final displayText = isStreamingTail
        ? '${msg.text} ▍'
        : (msg.text.isEmpty ? '...' : msg.text);
    final koreanTarget =
        isUser ? '' : KoreanSpeechNormalizer.extractKoreanPreview(msg.text);

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: IeumSpace.s),
        padding: const EdgeInsets.all(IeumSpace.m),
        constraints: const BoxConstraints(maxWidth: 320),
        decoration: BoxDecoration(
          color: isUser ? IeumColors.indigoDeep : IeumColors.paper,
          borderRadius: BorderRadius.circular(IeumRadius.m),
          border: Border.all(
            color: isUser ? IeumColors.indigoRight : IeumColors.sand,
            width: 1.5,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              displayText,
              style: textTheme.bodyMedium?.copyWith(
                color: isUser ? IeumColors.cream : IeumColors.indigoDeep,
              ),
            ),
            if (!isUser && msg.feedbackNote != null) ...[
              const SizedBox(height: IeumSpace.s),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(IeumSpace.s),
                decoration: BoxDecoration(
                  color: IeumColors.sage.withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(IeumRadius.s),
                  border: Border.all(color: IeumColors.sageDark),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.tutorFeedbackLabel,
                      style: textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: IeumColors.sageDark,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      msg.feedbackNote!,
                      style: textTheme.bodySmall?.copyWith(
                        color: IeumColors.indigoDeep,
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
                    backgroundColor: IeumColors.indigoDeep,
                    borderColor: IeumColors.indigoRight,
                    borderRadius: IeumRadius.pill,
                    shadowDepth: 2,
                    padding: const EdgeInsets.symmetric(
                      horizontal: IeumSpace.m,
                      vertical: IeumSpace.xs + 2,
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
                          style: const TextStyle(
                            fontSize: IeumTypography.captionSize,
                            fontWeight: FontWeight.w700,
                            color: IeumColors.cream,
                          ),
                        ),
                      ],
                    ),
                  ),
                  PressableBlock(
                    onTap: () => _speakMessage(msg.text, rate: 0.75),
                    backgroundColor: IeumColors.cream,
                    borderColor: IeumColors.sand,
                    borderRadius: IeumRadius.pill,
                    shadowDepth: 1,
                    padding: const EdgeInsets.symmetric(
                      horizontal: IeumSpace.s + 2,
                      vertical: IeumSpace.xs + 2,
                    ),
                    child: Text(
                      l10n.tutorSlowVoice,
                      style: const TextStyle(
                        fontSize: IeumTypography.captionSize,
                        fontWeight: FontWeight.w700,
                        color: IeumColors.indigoDeep,
                      ),
                    ),
                  ),
                  if (koreanTarget.isNotEmpty)
                    PressableBlock(
                      onTap: () =>
                          _toggleMic(pronunciationTarget: koreanTarget),
                      backgroundColor: IeumColors.gold.withValues(alpha: 0.4),
                      borderColor: IeumColors.goldDark,
                      borderRadius: IeumRadius.pill,
                      shadowDepth: 1,
                      padding: const EdgeInsets.symmetric(
                        horizontal: IeumSpace.s + 2,
                        vertical: IeumSpace.xs + 2,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const AnimatedVoxelIcon(
                            assetId: 'ui.icon.mic',
                            size: 16,
                            playing: false,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            l10n.tutorCheckPronunciation,
                            style: const TextStyle(
                              fontSize: IeumTypography.captionSize,
                              fontWeight: FontWeight.w700,
                              color: IeumColors.indigoDeep,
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
      ),
    );
  }

  Widget _buildQuickReplies(IeumL10n l10n, TextTheme textTheme) {
    final chips = l10n.quickReplies;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: IeumSpace.m,
        vertical: IeumSpace.s,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.quickReplyLabel, style: textTheme.bodySmall),
          const SizedBox(height: IeumSpace.xs),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: List.generate(chips.length, (idx) {
                return Padding(
                  padding: const EdgeInsets.only(right: IeumSpace.s),
                  child: StaggerIn(
                    index: idx,
                    child: PressableBlock(
                      onTap: () => _submit(chips[idx]),
                      backgroundColor: IeumColors.sand.withValues(alpha: 0.45),
                      borderColor: IeumColors.sand,
                      borderRadius: IeumRadius.pill,
                      shadowDepth: 2,
                      padding: const EdgeInsets.symmetric(
                        horizontal: IeumSpace.m,
                        vertical: IeumSpace.s,
                      ),
                      child: Text(
                        chips[idx],
                        style: const TextStyle(
                          fontSize: IeumTypography.captionSize,
                          fontWeight: FontWeight.w700,
                          color: IeumColors.indigoDeep,
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildComposer(TutorState tutorState, IeumL10n l10n) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        IeumSpace.m,
        0,
        IeumSpace.m,
        IeumSpace.s,
      ),
      child: Row(
        children: [
          PressableBlock(
            onTap: _toggleMic,
            backgroundColor: tutorState.isListening
                ? IeumColors.terracotta
                : IeumColors.paper,
            borderColor: tutorState.isListening
                ? IeumColors.terracottaDark
                : IeumColors.sand,
            borderRadius: IeumRadius.pill,
            padding: const EdgeInsets.all(IeumSpace.s + 2),
            semanticLabel: l10n.voiceOverToggleTitle,
            child: AnimatedVoxelIcon(
              assetId: 'ui.icon.mic',
              size: 24,
              playing: tutorState.isListening,
            ),
          ),
          const SizedBox(width: IeumSpace.s),
          Expanded(
            child: TextField(
              controller: _inputController,
              onChanged: (_) => _resetSleepTimer(),
              onSubmitted: tutorState.isStreaming ? null : (_) => _submit(),
              decoration: InputDecoration(
                hintText: l10n.tutorPlaceholder,
                filled: true,
                fillColor: IeumColors.paper,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: IeumSpace.m,
                  vertical: IeumSpace.s + 2,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(IeumRadius.pill),
                  borderSide: const BorderSide(color: IeumColors.sand),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(IeumRadius.pill),
                  borderSide:
                      const BorderSide(color: IeumColors.indigoDeep, width: 2),
                ),
              ),
            ),
          ),
          const SizedBox(width: IeumSpace.s),
          PressableBlock(
            onTap: tutorState.isStreaming ? null : () => _submit(),
            backgroundColor: IeumColors.indigoDeep,
            borderColor: IeumColors.indigoRight,
            borderRadius: IeumRadius.pill,
            padding: const EdgeInsets.symmetric(
              horizontal: IeumSpace.m,
              vertical: IeumSpace.s + 4,
            ),
            child: Text(
              l10n.sendLabel,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: IeumColors.cream,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
