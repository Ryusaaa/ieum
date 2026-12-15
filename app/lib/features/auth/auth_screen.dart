import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ieum_app/core/feedback/feedback_service.dart';
import 'package:ieum_app/core/l10n/ieum_l10n.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';
import 'package:ieum_app/core/widgets/pressable_block.dart';
import 'package:ieum_app/core/widgets/stagger_in.dart';
import 'package:ieum_app/core/widgets/voxel_button.dart';
import 'package:ieum_app/features/auth/auth_controller.dart';
import 'package:ieum_app/features/avatar/avatar_state.dart';
import 'package:ieum_app/features/avatar/voxel_avatar.dart';
import 'package:ieum_app/models/profile_models.dart';
import 'package:ieum_app/routing/app_router.dart';
import 'package:ieum_app/state/session_controller.dart';

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  final TextEditingController _emailController =
      TextEditingController(text: 'learner@ieum.id');
  final TextEditingController _passwordController =
      TextEditingController(text: 'password123');
  final TextEditingController _nameController = TextEditingController();
  bool _isRegister = false;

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
      IeumFeedback.play(FeedbackType.correct);
      context.go(IeumRoutes.home);
    } else {
      IeumFeedback.play(FeedbackType.error);
    }
  }

  @override
  Widget build(BuildContext context) {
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
                  index: 0, child: _buildHeroCard(profile, l10n, textTheme)),
              const SizedBox(height: IeumSpace.m),
              StaggerIn(index: 1, child: _buildModeToggle(l10n)),
              const SizedBox(height: IeumSpace.m),
              if (_isRegister) ...[
                _buildField(
                  controller: _nameController,
                  label: l10n.displayNameLabel,
                  obscure: false,
                ),
                const SizedBox(height: IeumSpace.s),
              ],
              _buildField(
                controller: _emailController,
                label: l10n.emailLabel,
                obscure: false,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: IeumSpace.s),
              _buildField(
                controller: _passwordController,
                label: l10n.passwordLabel,
                obscure: true,
              ),
              if (auth.errorMessage != null) ...[
                const SizedBox(height: IeumSpace.s),
                Text(
                  auth.errorMessage!,
                  style: textTheme.bodySmall?.copyWith(
                    color: IeumColors.terracottaDark,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
              const SizedBox(height: IeumSpace.m),
              Text(
                l10n.appLanguageLabel,
                style: textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: IeumColors.indigoDeep,
                ),
              ),
              const SizedBox(height: IeumSpace.s),
              _buildLanguageRow(profile.preferredLanguage),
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
                label: l10n.continueOffline,
                variant: VoxelButtonVariant.surface,
                expand: true,
                onTap: () {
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
    UserProfile profile,
    IeumL10n l10n,
    TextTheme textTheme,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: IeumSpace.m,
        vertical: IeumSpace.l,
      ),
      decoration: BoxDecoration(
        color: IeumColors.indigoDeep,
        borderRadius: BorderRadius.circular(IeumRadius.l),
        boxShadow: const [
          BoxShadow(
            color: IeumColors.indigoRight,
            offset: Offset(0, 6),
            blurRadius: 0,
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            l10n.wordmark,
            style: textTheme.headlineMedium?.copyWith(
              fontSize: IeumTypography.displayHeroSize,
              color: IeumColors.cream,
            ),
          ),
          const SizedBox(height: IeumSpace.s),
          VoxelAvatar(
            config: profile.avatarConfig,
            size: 112,
            state: IeumCharacterState.wave,
            semanticLabel: l10n.appName,
          ),
          const SizedBox(height: IeumSpace.s),
          Text(
            l10n.authSubtitle,
            style: textTheme.bodyMedium?.copyWith(color: IeumColors.gold),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildModeToggle(IeumL10n l10n) {
    return Container(
      padding: const EdgeInsets.all(IeumSpace.xs),
      decoration: BoxDecoration(
        color: IeumColors.sand.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(IeumRadius.pill),
      ),
      child: Row(
        children: [
          _buildSegmentPill(
            label: l10n.signIn,
            active: !_isRegister,
            onTap: () => setState(() => _isRegister = false),
          ),
          _buildSegmentPill(
            label: l10n.signUp,
            active: _isRegister,
            onTap: () => setState(() => _isRegister = true),
          ),
        ],
      ),
    );
  }

  Widget _buildSegmentPill({
    required String label,
    required bool active,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: PressableBlock(
        onTap: onTap,
        feedbackType: FeedbackType.tab,
        backgroundColor: active ? IeumColors.paper : Colors.transparent,
        borderColor: active ? IeumColors.sand : Colors.transparent,
        shadowDepth: active ? 2 : 0,
        borderRadius: IeumRadius.pill,
        padding: const EdgeInsets.symmetric(vertical: IeumSpace.s),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontWeight: active ? FontWeight.w700 : FontWeight.w500,
              color: IeumColors.indigoDeep,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required bool obscure,
    TextInputType? keyboardType,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: IeumTypography.captionSize,
            fontWeight: FontWeight.w700,
            color: IeumColors.indigoDeep,
          ),
        ),
        const SizedBox(height: IeumSpace.xs),
        TextField(
          controller: controller,
          obscureText: obscure,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            filled: true,
            fillColor: IeumColors.paper,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: IeumSpace.m,
              vertical: IeumSpace.s + 4,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(IeumRadius.m),
              borderSide: const BorderSide(color: IeumColors.sand, width: 1.5),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(IeumRadius.m),
              borderSide:
                  const BorderSide(color: IeumColors.indigoDeep, width: 2),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLanguageRow(PreferredLanguage current) {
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
              padding: const EdgeInsets.symmetric(vertical: IeumSpace.s),
              child: Center(
                child: Text(
                  lang.label,
                  style: TextStyle(
                    fontSize: IeumTypography.captionSize,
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
}
