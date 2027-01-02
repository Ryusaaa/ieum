import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ieum_app/assets/asset_catalog.dart';
import 'package:ieum_app/core/feedback/feedback_service.dart';
import 'package:ieum_app/core/l10n/ieum_l10n.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';
import 'package:ieum_app/core/widgets/ieum_bottom_nav.dart';
import 'package:ieum_app/core/widgets/ieum_top_bar.dart';
import 'package:ieum_app/core/widgets/pressable_block.dart';
import 'package:ieum_app/core/widgets/voxel_button.dart';
import 'package:ieum_app/features/auth/auth_controller.dart';
import 'package:ieum_app/features/settings/settings_controller.dart';
import 'package:ieum_app/models/profile_models.dart';
import 'package:ieum_app/routing/app_router.dart';
import 'package:ieum_app/state/progress_store.dart';
import 'package:ieum_app/state/session_controller.dart';
import 'package:ieum_app/state/srs_controller.dart';
import 'package:ieum_app/state/topik_controller.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  static const int _levelCount = 6;

  int? _pendingTopikLevel;
  String? _appliedBanner;

  Future<void> _pickExamDate(UserProfile profile) async {
    final now = ref.read(progressClockProvider)();
    final today = DateTime(now.year, now.month, now.day);
    final initial = profile.targetExamDate != null &&
            !profile.targetExamDate!.isBefore(today)
        ? profile.targetExamDate!
        : today.add(const Duration(days: 30));
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: today,
      lastDate: DateTime(today.year + 3, 12, 31),
    );
    if (picked != null && mounted) {
      ref.read(profileProvider.notifier).setTargetExamDate(picked);
    }
  }

  String _formatExamDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  Future<void> _applyTargetTopik(int level, IeumL10n l10n) async {
    IeumFeedback.play(FeedbackType.open);
    setState(() => _appliedBanner = null);
    await ref.read(topikSessionProvider.notifier).applyTargetLevel(level);
    if (!mounted) {
      return;
    }
    IeumFeedback.play(FeedbackType.complete);
    setState(() {
      _pendingTopikLevel = level;
      _appliedBanner = l10n.targetAppliedNotice(level);
    });
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.ieumTokens;
    final profile = ref.watch(profileProvider);
    final settings = ref.watch(settingsProvider);
    final settingsCtrl = ref.read(settingsProvider.notifier);
    final auth = ref.watch(authProvider);
    final deck = ref.watch(srsProvider);
    final topikState = ref.watch(topikSessionProvider);
    final l10n = IeumL10n.of(profile.preferredLanguage);
    final textTheme = Theme.of(context).textTheme;
    final selectedLevel = _pendingTopikLevel ?? profile.targetTopikLevel;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            IeumTopBar(title: l10n.settingsTitle),
            Expanded(
              child: ClipRect(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(IeumSpace.m),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(l10n.audioSectionTitle,
                          style: textTheme.titleMedium),
                      const SizedBox(height: IeumSpace.s),
                      PressableBlock(
                        padding: const EdgeInsets.all(IeumSpace.m),
                        child: Column(
                          children: [
                            _switchRow(
                              tokens: tokens,
                              icon: Icons.volume_up_rounded,
                              title: l10n.buttonSfxTitle,
                              subtitle: l10n.buttonSfxSub,
                              value: settings.sfxEnabled,
                              onChanged: settingsCtrl.setSfxEnabled,
                              textTheme: textTheme,
                            ),
                            Divider(color: tokens.border),
                            _switchRow(
                              tokens: tokens,
                              icon: Icons.record_voice_over_rounded,
                              title: l10n.voiceOverToggleTitle,
                              subtitle: l10n.voiceOverToggleSub,
                              value: settings.voiceOverEnabled,
                              onChanged: settingsCtrl.setVoiceOverEnabled,
                              textTheme: textTheme,
                            ),
                            Divider(color: tokens.border),
                            _switchRow(
                              tokens: tokens,
                              icon: Icons.vibration_rounded,
                              title: l10n.hapticToggleTitle,
                              subtitle: '',
                              value: settings.hapticsEnabled,
                              onChanged: settingsCtrl.setHapticsEnabled,
                              textTheme: textTheme,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: IeumSpace.m),
                      Text(l10n.themeSectionTitle,
                          style: textTheme.titleMedium),
                      const SizedBox(height: IeumSpace.s),
                      _buildThemeSelector(
                        tokens,
                        settings.themePreference,
                        settingsCtrl,
                        l10n,
                      ),
                      const SizedBox(height: IeumSpace.m),
                      Text(l10n.interfaceLangTitle,
                          style: textTheme.titleMedium),
                      const SizedBox(height: IeumSpace.s),
                      _buildLanguageSelector(tokens, profile.preferredLanguage),
                      const SizedBox(height: IeumSpace.m),
                      Text(l10n.targetTopikTitle, style: textTheme.titleMedium),
                      const SizedBox(height: IeumSpace.s),
                      _buildTopikLevels(tokens, selectedLevel),
                      const SizedBox(height: IeumSpace.s),
                      _buildExamDateRow(
                        tokens: tokens,
                        profile: profile,
                        l10n: l10n,
                        textTheme: textTheme,
                      ),
                      const SizedBox(height: IeumSpace.s),
                      VoxelButton(
                        label: l10n.applyTargetCta,
                        variant: VoxelButtonVariant.primary,
                        expand: true,
                        isLoading: topikState.isRefreshing,
                        onTap: topikState.isRefreshing
                            ? null
                            : () => _applyTargetTopik(selectedLevel, l10n),
                      ),
                      if (topikState.isRefreshing) ...[
                        const SizedBox(height: IeumSpace.s),
                        Container(
                          padding: const EdgeInsets.all(IeumSpace.m),
                          decoration: BoxDecoration(
                            color: tokens.surface,
                            borderRadius: BorderRadius.circular(IeumRadius.m),
                            border: Border.all(color: tokens.border),
                          ),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: IeumElevation.raised,
                                    ),
                                  ),
                                  const SizedBox(width: IeumSpace.s),
                                  Expanded(
                                    child: Text(
                                      l10n.refreshingQuestionsLabel,
                                      style: textTheme.bodySmall?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: IeumSpace.xs),
                              const LinearProgressIndicator(),
                            ],
                          ),
                        ),
                      ],
                      if (_appliedBanner != null &&
                          !topikState.isRefreshing) ...[
                        const SizedBox(height: IeumSpace.s),
                        Container(
                          padding: const EdgeInsets.all(IeumSpace.s),
                          decoration: BoxDecoration(
                            color: tokens.surface,
                            borderRadius: BorderRadius.circular(IeumRadius.s),
                            border: Border.all(color: tokens.successBorder),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.check_circle_outline_rounded,
                                size: 16,
                                color: tokens.successText,
                              ),
                              const SizedBox(width: IeumSpace.xs),
                              Flexible(
                                child: Text(
                                  _appliedBanner!,
                                  textAlign: TextAlign.center,
                                  style: textTheme.bodySmall?.copyWith(
                                    color: tokens.successText,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: IeumSpace.m),
                      Text(l10n.contentSettingsLibraryTitle,
                          style: textTheme.titleMedium),
                      const SizedBox(height: IeumSpace.s),
                      PressableBlock(
                        onTap: () => context.push(IeumRoutes.contentLibrary),
                        feedbackType: FeedbackType.open,
                        padding: const EdgeInsets.all(IeumSpace.m),
                        semanticLabel: l10n.contentSettingsLibraryTitle,
                        child: Row(
                          children: [
                            Image.asset(
                              AssetCatalog.resolve(
                                  'world.learning_objects.vocab_book'),
                              width: IeumSpace.xl,
                              height: IeumSpace.xl,
                            ),
                            const SizedBox(width: IeumSpace.m),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.contentLibraryTitle,
                                    style: textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    l10n.contentSettingsLibrarySub,
                                    style: textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.chevron_right_rounded,
                              color: tokens.textSecondary,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: IeumSpace.m),
                      Text(l10n.accountSyncTitle, style: textTheme.titleMedium),
                      const SizedBox(height: IeumSpace.s),
                      PressableBlock(
                        padding: const EdgeInsets.all(IeumSpace.m),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${l10n.emailLabel}: ${auth.email.isEmpty ? '-' : auth.email}',
                              style: textTheme.bodyMedium,
                            ),
                            const SizedBox(height: IeumSpace.xs),
                            Text(
                              l10n.offlineQueueLabel(deck.pendingEvents.length),
                              style: textTheme.bodySmall?.copyWith(
                                color: tokens.successText,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: IeumSpace.m),
                      VoxelButton(
                        label: l10n.logoutButton,
                        variant: VoxelButtonVariant.danger,
                        expand: true,
                        onTap: () async {
                          await ref.read(authProvider.notifier).logout();
                          if (context.mounted) {
                            context.go(IeumRoutes.onboarding);
                          }
                        },
                      ),
                      const SizedBox(height: IeumSpace.m),
                      Row(
                        children: [
                          Expanded(
                            child: VoxelButton(
                              label: 'Widget Gallery',
                              variant: VoxelButtonVariant.surface,
                              onTap: () =>
                                  context.push(IeumRoutes.widgetGallery),
                            ),
                          ),
                          const SizedBox(width: IeumSpace.s),
                          Expanded(
                            child: VoxelButton(
                              label: 'Avatar Debug',
                              variant: VoxelButtonVariant.surface,
                              onTap: () => context.push(IeumRoutes.avatarDebug),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: IeumBottomNav(currentIndex: 4, l10n: l10n),
    );
  }

  Widget _switchRow({
    required IeumThemeTokens tokens,
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
    required TextTheme textTheme,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(IeumSpace.s),
          decoration: BoxDecoration(
            color: tokens.surfaceMuted,
            borderRadius: BorderRadius.circular(IeumRadius.s),
            border: Border.all(color: tokens.border),
          ),
          child: Icon(icon, size: 22, color: tokens.textPrimary),
        ),
        const SizedBox(width: IeumSpace.m),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (subtitle.isNotEmpty)
                Text(subtitle, style: textTheme.bodySmall),
            ],
          ),
        ),
        Switch(
          value: value,
          activeTrackColor: IeumColors.moss,
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildThemeSelector(
    IeumThemeTokens tokens,
    IeumThemePreference current,
    SettingsController settingsCtrl,
    IeumL10n l10n,
  ) {
    final rows = [
      [
        (IeumThemePreference.system, l10n.themeSystem, tokens.textSecondary),
        (IeumThemePreference.light, l10n.themeLight, IeumColors.paper),
      ],
      [
        (IeumThemePreference.dark, l10n.themeDark, IeumColors.night),
        (IeumThemePreference.sky, l10n.themeSky, IeumColors.skyPrimary),
      ],
      [
        (
          IeumThemePreference.sakura,
          l10n.themeSakura,
          IeumColors.sakuraPrimary
        ),
        (
          IeumThemePreference.matcha,
          l10n.themeMatcha,
          IeumColors.matchaPrimary
        ),
      ],
      [
        (
          IeumThemePreference.lavender,
          l10n.themeLavender,
          IeumColors.lavenderPrimary,
        ),
        (IeumThemePreference.hanji, l10n.themeHanji, IeumColors.hanjiPrimary),
      ],
    ];
    return Column(
      children: [
        for (var r = 0; r < rows.length; r++) ...[
          if (r > 0) const SizedBox(height: IeumSpace.s),
          Row(
            children: [
              for (var c = 0; c < rows[r].length; c++) ...[
                if (c > 0) const SizedBox(width: IeumSpace.s),
                Expanded(
                  child: _buildThemeOption(
                    tokens: tokens,
                    label: rows[r][c].$2,
                    swatch: rows[r][c].$3,
                    active: current == rows[r][c].$1,
                    onTap: () => settingsCtrl.setThemePreference(rows[r][c].$1),
                  ),
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildThemeOption({
    required IeumThemeTokens tokens,
    required String label,
    required Color swatch,
    required bool active,
    required VoidCallback onTap,
  }) {
    return PressableBlock(
      onTap: onTap,
      feedbackType: FeedbackType.tab,
      backgroundColor: active ? tokens.selectedFill : tokens.surface,
      borderColor: active ? tokens.selectedBorder : tokens.border,
      padding: const EdgeInsets.symmetric(
        vertical: IeumSpace.sPlus,
        horizontal: IeumSpace.s,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: IeumSpace.mMinus,
            height: IeumSpace.mMinus,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: swatch,
              border: Border.all(
                color: active ? tokens.onSelectedFill : tokens.border,
              ),
            ),
          ),
          const SizedBox(width: IeumSpace.xs),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: IeumTypography.captionSize,
                fontWeight: FontWeight.w700,
                color: active ? tokens.onSelectedFill : tokens.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLanguageSelector(
    IeumThemeTokens tokens,
    PreferredLanguage current,
  ) {
    return Row(
      children: PreferredLanguage.values.map((lang) {
        final active = lang == current;
        final isLast = lang == PreferredLanguage.ko;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: isLast ? 0 : IeumSpace.s),
            child: PressableBlock(
              onTap: () => ref.read(profileProvider.notifier).setLanguage(lang),
              feedbackType: FeedbackType.toggle,
              backgroundColor: active ? tokens.selectedFill : tokens.surface,
              borderColor: active ? tokens.selectedBorder : tokens.border,
              borderRadius: IeumRadius.s,
              padding: const EdgeInsets.symmetric(vertical: IeumSpace.m),
              child: Center(
                child: Text(
                  lang.label,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: active ? tokens.onSelectedFill : tokens.textPrimary,
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildTopikLevels(IeumThemeTokens tokens, int selectedLevel) {
    return Row(
      children: List.generate(_levelCount, (idx) {
        final level = idx + 1;
        final active = level == selectedLevel;
        final isLast = idx == _levelCount - 1;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: isLast ? 0 : IeumSpace.xs),
            child: PressableBlock(
              onTap: () => setState(() {
                _pendingTopikLevel = level;
                _appliedBanner = null;
              }),
              feedbackType: FeedbackType.toggle,
              backgroundColor: active ? tokens.selectedFill : tokens.surface,
              borderColor: active ? tokens.selectedBorder : tokens.border,
              borderRadius: IeumRadius.s,
              padding: const EdgeInsets.symmetric(vertical: IeumSpace.sPlus),
              child: Center(
                child: Text(
                  '$level',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: active ? tokens.onSelectedFill : tokens.textPrimary,
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildExamDateRow({
    required IeumThemeTokens tokens,
    required UserProfile profile,
    required IeumL10n l10n,
    required TextTheme textTheme,
  }) {
    final now = ref.read(progressClockProvider)();
    final daysLeft = profile.daysUntilExam(now);
    final examDate = profile.targetExamDate;
    return PressableBlock(
      padding: const EdgeInsets.symmetric(
        horizontal: IeumSpace.m,
        vertical: IeumSpace.sPlus,
      ),
      child: Row(
        children: [
          Icon(
            Icons.event_outlined,
            size: 20,
            color: tokens.textSecondary,
          ),
          const SizedBox(width: IeumSpace.s),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.examDateOptionalLabel,
                  style: textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: tokens.textPrimary,
                  ),
                ),
                Text(
                  examDate == null
                      ? l10n.examDateNotSetLabel
                      : '${_formatExamDate(examDate)}${daysLeft != null ? ' • ${l10n.examCountdownBadge(daysLeft)}' : ''}',
                  style: textTheme.bodySmall?.copyWith(
                    color: tokens.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (examDate != null)
            IconButton(
              key: const ValueKey('settings_exam_date_clear_btn'),
              onPressed: () =>
                  ref.read(profileProvider.notifier).setTargetExamDate(null),
              tooltip: l10n.examDateClearLabel,
              icon: Icon(
                Icons.close_rounded,
                size: 18,
                color: tokens.textSecondary,
              ),
            ),
          PressableBlock(
            key: const ValueKey('settings_exam_date_btn'),
            onTap: () => _pickExamDate(profile),
            feedbackType: FeedbackType.open,
            backgroundColor: tokens.surfaceMuted,
            borderColor: tokens.border,
            borderRadius: IeumRadius.s,
            padding: const EdgeInsets.symmetric(
              horizontal: IeumSpace.sPlus,
              vertical: IeumSpace.xsPlus,
            ),
            child: Text(
              l10n.examDatePickCta,
              style: textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: tokens.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
