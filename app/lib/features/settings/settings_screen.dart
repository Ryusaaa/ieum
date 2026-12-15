import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ieum_app/assets/asset_catalog.dart';
import 'package:ieum_app/core/feedback/feedback_service.dart';
import 'package:ieum_app/core/l10n/ieum_l10n.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';
import 'package:ieum_app/core/widgets/ieum_bottom_nav.dart';
import 'package:ieum_app/core/widgets/pressable_block.dart';
import 'package:ieum_app/core/widgets/voxel_button.dart';
import 'package:ieum_app/features/auth/auth_controller.dart';
import 'package:ieum_app/features/settings/settings_controller.dart';
import 'package:ieum_app/models/profile_models.dart';
import 'package:ieum_app/routing/app_router.dart';
import 'package:ieum_app/state/session_controller.dart';
import 'package:ieum_app/state/srs_controller.dart';
import 'package:ieum_app/state/topik_controller.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  int? _pendingTopikLevel;
  String? _appliedBanner;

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
        child: ListView(
          padding: const EdgeInsets.all(IeumSpace.m),
          children: [
            _buildHeader(context, l10n, textTheme),
            const SizedBox(height: IeumSpace.m),
            Text(l10n.audioSectionTitle, style: textTheme.titleMedium),
            const SizedBox(height: IeumSpace.s),
            PressableBlock(
              padding: const EdgeInsets.all(IeumSpace.m),
              child: Column(
                children: [
                  _switchRow(
                    assetId: 'ui.icon.speaker',
                    title: l10n.buttonSfxTitle,
                    subtitle: l10n.buttonSfxSub,
                    value: settings.sfxEnabled,
                    onChanged: settingsCtrl.setSfxEnabled,
                    textTheme: textTheme,
                  ),
                  const Divider(color: IeumColors.cream),
                  _switchRow(
                    assetId: 'ui.icon.mic',
                    title: l10n.voiceOverToggleTitle,
                    subtitle: l10n.voiceOverToggleSub,
                    value: settings.voiceOverEnabled,
                    onChanged: settingsCtrl.setVoiceOverEnabled,
                    textTheme: textTheme,
                  ),
                  const Divider(color: IeumColors.cream),
                  _switchRow(
                    assetId: 'ui.icon.flame',
                    title: l10n.hapticToggleTitle,
                    subtitle: '',
                    value: settings.hapticsEnabled,
                    onChanged: settingsCtrl.setHapticsEnabled,
                    textTheme: textTheme,
                  ),
                  const Divider(color: IeumColors.cream),
                  _switchRow(
                    assetId: 'ui.icon.settings',
                    title: l10n.reduceMotionTitle,
                    subtitle: '',
                    value: settings.reduceMotion,
                    onChanged: settingsCtrl.setReduceMotion,
                    textTheme: textTheme,
                  ),
                ],
              ),
            ),
            const SizedBox(height: IeumSpace.m),
            Text(l10n.interfaceLangTitle, style: textTheme.titleMedium),
            const SizedBox(height: IeumSpace.s),
            _buildLanguageSelector(profile.preferredLanguage),
            const SizedBox(height: IeumSpace.m),
            Text(l10n.targetTopikTitle, style: textTheme.titleMedium),
            const SizedBox(height: IeumSpace.s),
            _buildTopikLevels(selectedLevel),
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
                  color: IeumColors.paper,
                  borderRadius: BorderRadius.circular(IeumRadius.m),
                  border: Border.all(color: IeumColors.indigoDeep),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2.5),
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
            if (_appliedBanner != null && !topikState.isRefreshing) ...[
              const SizedBox(height: IeumSpace.s),
              Container(
                padding: const EdgeInsets.all(IeumSpace.s),
                decoration: BoxDecoration(
                  color: IeumColors.sage.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(IeumRadius.s),
                  border: Border.all(color: IeumColors.sageDark),
                ),
                child: Text(
                  _appliedBanner!,
                  textAlign: TextAlign.center,
                  style: textTheme.bodySmall?.copyWith(
                    color: IeumColors.sageDark,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
            const SizedBox(height: IeumSpace.m),
            Text(l10n.accountSyncTitle, style: textTheme.titleMedium),
            const SizedBox(height: IeumSpace.s),
            PressableBlock(
              padding: const EdgeInsets.all(IeumSpace.m),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${l10n.emailLabel}: ${auth.email}',
                      style: textTheme.bodyMedium),
                  const SizedBox(height: IeumSpace.xs),
                  Text(
                    l10n.offlineQueueLabel(deck.pendingEvents.length),
                    style: textTheme.bodySmall?.copyWith(
                      color: IeumColors.sageDark,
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
                    onTap: () => context.push(IeumRoutes.widgetGallery),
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
      bottomNavigationBar: IeumBottomNav(currentIndex: 4, l10n: l10n),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    IeumL10n l10n,
    TextTheme textTheme,
  ) {
    return Container(
      padding: const EdgeInsets.all(IeumSpace.m),
      decoration: BoxDecoration(
        color: IeumColors.indigoDeep,
        borderRadius: BorderRadius.circular(IeumRadius.l),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () {
              IeumFeedback.play(FeedbackType.tap);
              if (context.canPop()) {
                context.pop();
              } else {
                context.go(IeumRoutes.home);
              }
            },
            icon: const Icon(Icons.arrow_back, color: IeumColors.cream),
          ),
          Container(
            padding: const EdgeInsets.all(IeumSpace.s),
            decoration: BoxDecoration(
              color: IeumColors.indigoLeft,
              borderRadius: BorderRadius.circular(IeumRadius.s),
            ),
            child: Image.asset(
              AssetCatalog.resolve('ui.icon.settings'),
              width: 32,
              height: 32,
            ),
          ),
          const SizedBox(width: IeumSpace.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.settingsTitle,
                  style: textTheme.titleMedium?.copyWith(
                    color: IeumColors.cream,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  l10n.settingsSubtitle,
                  style: textTheme.bodySmall?.copyWith(color: IeumColors.gold),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _switchRow({
    required String assetId,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
    required TextTheme textTheme,
  }) {
    return Row(
      children: [
        Image.asset(AssetCatalog.resolve(assetId), width: 32, height: 32),
        const SizedBox(width: IeumSpace.m),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  )),
              if (subtitle.isNotEmpty)
                Text(subtitle, style: textTheme.bodySmall),
            ],
          ),
        ),
        Switch(
          value: value,
          activeTrackColor: IeumColors.sage,
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildLanguageSelector(PreferredLanguage current) {
    return Row(
      children: PreferredLanguage.values.map((lang) {
        final active = lang == current;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              right: lang == PreferredLanguage.ko ? 0 : IeumSpace.s,
            ),
            child: PressableBlock(
              onTap: () => ref.read(profileProvider.notifier).setLanguage(lang),
              feedbackType: FeedbackType.toggle,
              backgroundColor:
                  active ? IeumColors.indigoDeep : IeumColors.paper,
              borderColor: active ? IeumColors.indigoRight : IeumColors.sand,
              borderRadius: IeumRadius.s,
              padding: const EdgeInsets.symmetric(vertical: IeumSpace.m),
              child: Center(
                child: Text(
                  lang.label,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: active ? IeumColors.cream : IeumColors.indigoDeep,
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildTopikLevels(int selectedLevel) {
    return Row(
      children: List.generate(6, (idx) {
        final level = idx + 1;
        final active = level == selectedLevel;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: idx == 5 ? 0 : IeumSpace.xs),
            child: PressableBlock(
              onTap: () => setState(() {
                _pendingTopikLevel = level;
                _appliedBanner = null;
              }),
              feedbackType: FeedbackType.toggle,
              backgroundColor: active ? IeumColors.gold : IeumColors.paper,
              borderColor: active ? IeumColors.goldDark : IeumColors.sand,
              borderRadius: IeumRadius.s,
              padding: const EdgeInsets.symmetric(vertical: IeumSpace.s + 2),
              child: Center(
                child: Text(
                  '$level',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: IeumColors.indigoDeep,
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}
