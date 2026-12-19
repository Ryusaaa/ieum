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
import 'package:ieum_app/core/widgets/ieum_formatted_text.dart';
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
    Future<void>(() {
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
          backgroundColor: IeumColors.clayDark,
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
                        s,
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
                        st,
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
              child: _buildHeaderCard(tokens, tutorState, l10n, textTheme),
            ),
            if (!koreanTtsReady)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: IeumSpace.m),
                child: _buildWarningBanner(
                  tokens,
                  l10n.ttsCheckMissing,
                  textTheme,
                ),
              ),
            if (!tutorState.isLiveMode || tutorState.statusNotice != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: IeumSpace.m),
                child: _buildModeBanner(tokens, tutorState, l10n, textTheme),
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
        ),
      ),
      bottomNavigationBar: IeumBottomNav(currentIndex: 3, l10n: l10n),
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

  Widget _buildHeaderCard(
    IeumThemeTokens tokens,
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
        color: tokens.bannerBackground,
        borderRadius: BorderRadius.circular(IeumRadius.l),
        border: Border.all(
          color: tokens.bannerBorder,
          width: tokens.cardBorderWidth,
        ),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () {
              IeumFeedback.play(FeedbackType.tap);
              context.go(IeumRoutes.home);
            },
            icon: Icon(Icons.arrow_back, color: tokens.onBannerPrimary),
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
                    color: tokens.onBannerPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  statusText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(
                    color: tokens.onBannerAccent,
                  ),
                ),
              ],
            ),
          ),
          PressableBlock(
            onTap: () => _openSandboxSheet(l10n, textTheme),
            backgroundColor: IeumColors.inkMuted,
            borderColor: IeumColors.inkSoft,
            borderRadius: IeumRadius.s,
            shadowDepth: IeumElevation.subtle,
            padding: const EdgeInsets.all(IeumSpace.s),
            semanticLabel: l10n.tutorSandboxTitle,
            child: Icon(
              Icons.tune_rounded,
              color: tokens.onBannerAccent,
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
    IeumThemeTokens tokens,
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

    final maxBubbleWidth =
        (MediaQuery.sizeOf(context).width * 0.84).clamp(280.0, 420.0);
    final bubbleRadius = BorderRadius.only(
      topLeft: const Radius.circular(IeumRadius.m),
      topRight: const Radius.circular(IeumRadius.m),
      bottomLeft: Radius.circular(isUser ? IeumRadius.m : IeumRadius.xs),
      bottomRight: Radius.circular(isUser ? IeumRadius.xs : IeumRadius.m),
    );

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: IeumSpace.s),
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
                  if (koreanTarget.isNotEmpty)
                    PressableBlock(
                      onTap: () =>
                          _toggleMic(pronunciationTarget: koreanTarget),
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
                      backgroundColor: tokens.surface,
                      borderColor: tokens.border,
                      borderRadius: IeumRadius.pill,
                      padding: const EdgeInsets.symmetric(
                        horizontal: IeumSpace.m,
                        vertical: IeumSpace.s,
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
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildComposer(
    IeumThemeTokens tokens,
    TutorState tutorState,
    IeumL10n l10n,
  ) {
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
            backgroundColor:
                tutorState.isListening ? tokens.primaryAction : tokens.surface,
            borderColor: tutorState.isListening
                ? tokens.primaryActionBorder
                : tokens.border,
            borderRadius: IeumRadius.pill,
            padding: const EdgeInsets.all(IeumSpace.sPlus),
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
                fillColor: tokens.surface,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: IeumSpace.m,
                  vertical: IeumSpace.sPlus,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(IeumRadius.pill),
                  borderSide: BorderSide(color: tokens.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(IeumRadius.pill),
                  borderSide: BorderSide(
                    color: tokens.textPrimary,
                    width: IeumSpace.xxs,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: IeumSpace.s),
          PressableBlock(
            onTap: tutorState.isStreaming ? null : () => _submit(),
            backgroundColor: tokens.primaryAction,
            borderColor: tokens.primaryActionBorder,
            shadowColor: tokens.primaryActionBorder,
            shadowDepth: IeumElevation.subtle,
            borderRadius: IeumRadius.pill,
            padding: const EdgeInsets.symmetric(
              horizontal: IeumSpace.m,
              vertical: IeumSpace.mMinus,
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
}
