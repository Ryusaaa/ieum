import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ieum_app/core/feedback/feedback_service.dart';
import 'package:ieum_app/core/l10n/ieum_l10n.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';
import 'package:ieum_app/core/widgets/ieum_popup_dialog.dart';
import 'package:ieum_app/core/widgets/pressable_block.dart';
import 'package:ieum_app/core/widgets/stagger_in.dart';
import 'package:ieum_app/core/widgets/voxel_button.dart';
import 'package:ieum_app/features/auth/auth_controller.dart';
import 'package:ieum_app/features/auth/study_goal_card.dart';
import 'package:ieum_app/features/avatar/avatar_state.dart';
import 'package:ieum_app/features/avatar/voxel_avatar.dart';
import 'package:ieum_app/models/profile_models.dart';
import 'package:ieum_app/routing/app_router.dart';
import 'package:ieum_app/state/progress_store.dart';
import 'package:ieum_app/state/session_controller.dart';

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  bool _isRegister = false;
  bool _obscurePassword = true;
  bool _didAutoNavigate = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && ref.read(authProvider).isSignedIn) {
        _redirectToHomeIfSignedIn();
      }
    });
  }

  void _redirectToHomeIfSignedIn() {
    if (_didAutoNavigate || !mounted) {
      return;
    }
    final router = GoRouter.maybeOf(context);
    if (router == null) {
      return;
    }
    _didAutoNavigate = true;
    router.go(IeumRoutes.home);
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final notifier = ref.read(authProvider.notifier);
    final ok = _isRegister
        ? await notifier.register(
            email: _emailController.text,
            password: _passwordController.text,
            displayName: _nameController.text,
          )
        : await notifier.login(
            email: _emailController.text,
            password: _passwordController.text,
          );
    if (!mounted) {
      return;
    }
    if (ok) {
      _didAutoNavigate = true;
      IeumFeedback.play(FeedbackType.correct);
      context.go(IeumRoutes.home);
    } else {
      IeumFeedback.play(FeedbackType.error);
    }
  }

  Future<void> _pickOnboardingExamDate(UserProfile profile) async {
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

  Future<void> _submitGoogle(IeumL10n l10n) async {
    final notifier = ref.read(authProvider.notifier);
    final ok = await notifier.loginWithGoogle();
    if (!mounted) {
      return;
    }
    if (ok) {
      _didAutoNavigate = true;
      IeumFeedback.play(FeedbackType.correct);
      context.go(IeumRoutes.home);
      return;
    }
    final pendingToken = ref.read(authProvider).pendingGoogleIdToken;
    if (pendingToken != null && pendingToken.isNotEmpty) {
      await _promptLinkPassword(l10n);
    }
  }

  Future<void> _promptLinkPassword(IeumL10n l10n) async {
    final pwdController = TextEditingController();
    final submitted = await showIeumPopupDialog<bool>(
      context: context,
      icon: Icons.link_rounded,
      title: l10n.googleLinkTitle,
      secondaryLabel: l10n.contentCancelCta,
      primaryLabel: l10n.googleLinkCta,
      onPrimary: () => Navigator.of(context).pop(true),
      body: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l10n.googleLinkBody),
          const SizedBox(height: IeumSpace.s),
          TextField(
            controller: pwdController,
            obscureText: true,
            decoration: InputDecoration(
              labelText: l10n.passwordLabel,
              border: const OutlineInputBorder(),
            ),
          ),
        ],
      ),
    );
    final password = pwdController.text;
    pwdController.dispose();
    if (!mounted) {
      return;
    }
    if (submitted != true || password.isEmpty) {
      ref.read(authProvider.notifier).clearPendingGoogleLink();
      return;
    }
    final ok =
        await ref.read(authProvider.notifier).linkGoogleWithPassword(password);
    if (ok && mounted) {
      _didAutoNavigate = true;
      IeumFeedback.play(FeedbackType.correct);
      context.go(IeumRoutes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AuthSessionState>(authProvider, (prev, next) {
      if ((prev == null || !prev.isSignedIn) && next.isSignedIn) {
        _redirectToHomeIfSignedIn();
      }
    });
    final tokens = context.ieumTokens;
    final profile = ref.watch(profileProvider);
    final auth = ref.watch(authProvider);
    final l10n = IeumL10n.of(profile.preferredLanguage);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(IeumSpace.m),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              StaggerIn(
                index: 0,
                child: _buildHeroCard(tokens, profile, l10n, textTheme),
              ),
              const SizedBox(height: IeumSpace.m),
              StudyGoalSelectorCard(
                keyPrefix: 'onboarding',
                l10n: l10n,
                selectedLevel: profile.targetTopikLevel,
                targetExamDate: profile.targetExamDate,
                now: ref.read(progressClockProvider)(),
                onSelectLevel: (level) => ref
                    .read(profileProvider.notifier)
                    .setTargetTopikLevel(level),
                onPickExamDate: () => _pickOnboardingExamDate(profile),
                onClearExamDate: () =>
                    ref.read(profileProvider.notifier).setTargetExamDate(null),
              ),
              const SizedBox(height: IeumSpace.m),
              StaggerIn(index: 1, child: _buildModeToggle(tokens, l10n)),
              const SizedBox(height: IeumSpace.m),
              if (_isRegister) ...[
                _buildField(
                  tokens: tokens,
                  controller: _nameController,
                  label: l10n.displayNameLabel,
                  obscure: false,
                ),
                const SizedBox(height: IeumSpace.s),
              ],
              _buildField(
                tokens: tokens,
                controller: _emailController,
                label: l10n.emailLabel,
                hintText: l10n.emailHint,
                obscure: false,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: IeumSpace.s),
              _buildField(
                tokens: tokens,
                controller: _passwordController,
                label: l10n.passwordLabel,
                hintText: l10n.passwordHint,
                obscure: _obscurePassword,
                suffixIcon: IconButton(
                  onPressed: () =>
                      setState(() => _obscurePassword = !_obscurePassword),
                  tooltip: _obscurePassword
                      ? l10n.showPasswordLabel
                      : l10n.hidePasswordLabel,
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    color: tokens.textSecondary,
                  ),
                ),
              ),
              if (auth.errorMessage != null) ...[
                const SizedBox(height: IeumSpace.s),
                Text(
                  auth.errorMessage!,
                  style: textTheme.bodySmall?.copyWith(
                    color: tokens.dangerText,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
              const SizedBox(height: IeumSpace.m),
              Text(
                l10n.appLanguageLabel,
                style: textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: tokens.textPrimary,
                ),
              ),
              const SizedBox(height: IeumSpace.s),
              _buildLanguageRow(tokens, profile.preferredLanguage),
              const SizedBox(height: IeumSpace.l),
              VoxelButton(
                label: _isRegister ? l10n.signUpAndStart : l10n.signInAndStart,
                variant: VoxelButtonVariant.primary,
                expand: true,
                isLoading: auth.isLoading,
                onTap: _submit,
              ),
              const SizedBox(height: IeumSpace.s),
              VoxelButton(
                label: l10n.continueWithGoogle,
                variant: VoxelButtonVariant.surface,
                expand: true,
                leading: const Icon(Icons.g_mobiledata_rounded, size: 22),
                onTap: auth.isLoading ? null : () => _submitGoogle(l10n),
              ),
              const SizedBox(height: IeumSpace.s),
              VoxelButton(
                label: l10n.continueOffline,
                variant: VoxelButtonVariant.surface,
                expand: true,
                onTap: () {
                  _didAutoNavigate = true;
                  ref.read(authProvider.notifier).enterOfflineDemo();
                  context.go(IeumRoutes.home);
                },
              ),
              const SizedBox(height: IeumSpace.s),
              Text(
                l10n.audioReadyNote,
                textAlign: TextAlign.center,
                style: textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeroCard(
    IeumThemeTokens tokens,
    UserProfile profile,
    IeumL10n l10n,
    TextTheme textTheme,
  ) {
    return Container(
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
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(IeumSpace.s),
            decoration: BoxDecoration(
              color: tokens.bannerBackground,
              borderRadius: BorderRadius.circular(IeumRadius.m),
              border: Border.all(
                color: tokens.bannerBorder,
                width: tokens.cardBorderWidth,
              ),
            ),
            child: VoxelAvatar(
              config: profile.avatarConfig,
              size: 84,
              state: IeumCharacterState.wave,
              semanticLabel: l10n.appName,
            ),
          ),
          const SizedBox(width: IeumSpace.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: IeumSpace.s,
                      height: IeumSpace.s,
                      decoration: BoxDecoration(
                        color: tokens.primaryAction,
                        borderRadius: BorderRadius.circular(IeumRadius.xs),
                      ),
                    ),
                    const SizedBox(width: IeumSpace.xs),
                    Container(
                      width: IeumSpace.s,
                      height: IeumSpace.s,
                      decoration: BoxDecoration(
                        color: tokens.badgeAccent,
                        borderRadius: BorderRadius.circular(IeumRadius.xs),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: IeumSpace.xs),
                Text(
                  l10n.onboardingWelcomeTitle,
                  style: textTheme.labelMedium?.copyWith(
                    color: tokens.primaryAction,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  l10n.wordmark,
                  style: textTheme.headlineMedium?.copyWith(
                    fontSize: IeumTypography.displayHeroSize,
                    color: tokens.textPrimary,
                  ),
                ),
                const SizedBox(height: IeumSpace.xxs),
                Text(
                  l10n.authSubtitle,
                  style: textTheme.bodySmall?.copyWith(
                    color: tokens.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModeToggle(IeumThemeTokens tokens, IeumL10n l10n) {
    return Container(
      padding: const EdgeInsets.all(IeumSpace.xs),
      decoration: BoxDecoration(
        color: tokens.border.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(IeumRadius.pill),
      ),
      child: Row(
        children: [
          _buildSegmentPill(
            tokens: tokens,
            label: l10n.signIn,
            active: !_isRegister,
            onTap: () => setState(() => _isRegister = false),
          ),
          _buildSegmentPill(
            tokens: tokens,
            label: l10n.signUp,
            active: _isRegister,
            onTap: () => setState(() => _isRegister = true),
          ),
        ],
      ),
    );
  }

  Widget _buildSegmentPill({
    required IeumThemeTokens tokens,
    required String label,
    required bool active,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: PressableBlock(
        onTap: onTap,
        feedbackType: FeedbackType.tab,
        backgroundColor: active ? tokens.surface : IeumColors.transparent,
        borderColor: active ? tokens.border : IeumColors.transparent,
        borderRadius: IeumRadius.pill,
        padding: const EdgeInsets.symmetric(vertical: IeumSpace.s),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontWeight: active ? FontWeight.w700 : FontWeight.w500,
              color: active ? tokens.textPrimary : tokens.textSecondary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildField({
    required IeumThemeTokens tokens,
    required TextEditingController controller,
    required String label,
    required bool obscure,
    String? hintText,
    Widget? suffixIcon,
    TextInputType? keyboardType,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: IeumTypography.captionSize,
            fontWeight: FontWeight.w700,
            color: tokens.textPrimary,
          ),
        ),
        const SizedBox(height: IeumSpace.xs),
        TextField(
          controller: controller,
          obscureText: obscure,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: TextStyle(color: tokens.textSecondary),
            suffixIcon: suffixIcon,
            filled: true,
            fillColor: tokens.surface,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: IeumSpace.m,
              vertical: IeumSpace.mMinus,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(IeumRadius.m),
              borderSide: BorderSide(
                color: tokens.border,
                width: tokens.cardBorderWidth,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(IeumRadius.m),
              borderSide: BorderSide(
                color: tokens.textPrimary,
                width: IeumSpace.xxs,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLanguageRow(IeumThemeTokens tokens, PreferredLanguage current) {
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
              padding: const EdgeInsets.symmetric(vertical: IeumSpace.s),
              child: Center(
                child: Text(
                  lang.label,
                  style: TextStyle(
                    fontSize: IeumTypography.captionSize,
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
}
