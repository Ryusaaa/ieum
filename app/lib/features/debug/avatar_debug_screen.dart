import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ieum_app/core/feedback/feedback_service.dart';
import 'package:ieum_app/core/motion/motion_scope.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';
import 'package:ieum_app/core/widgets/pressable_block.dart';
import 'package:ieum_app/features/avatar/avatar_state.dart';
import 'package:ieum_app/features/avatar/voxel_avatar.dart';
import 'package:ieum_app/features/avatar/voxel_avatar_builder.dart';
import 'package:ieum_app/features/avatar/voxel_tutor.dart';
import 'package:ieum_app/models/profile_models.dart';
import 'package:ieum_app/routing/app_router.dart';

class AvatarDebugScreen extends StatefulWidget {
  const AvatarDebugScreen({super.key});

  @override
  State<AvatarDebugScreen> createState() => _AvatarDebugScreenState();
}

class _AvatarDebugScreenState extends State<AvatarDebugScreen> {
  IeumCharacterState _characterState = IeumCharacterState.idle;
  double _amplitude = 0.65;
  bool _reduceMotion = false;
  AvatarConfig _avatarConfig = const AvatarConfig(
    base: 'default',
    preset: 'preset_01',
    palette: {'background': '#2B3552', 'accent': '#C7A25A'},
    layers: AvatarLayers(),
  );

  @override
  Widget build(BuildContext context) {
    final tokens = context.ieumTokens;
    final textTheme = Theme.of(context).textTheme;
    return MotionScope(
      reduceMotionOverride: _reduceMotion,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Avatar & Tutor Debug'),
          leading: IconButton(
            onPressed: () {
              IeumFeedback.play(FeedbackType.tap);
              context.go(IeumRoutes.home);
            },
            icon: const Icon(Icons.arrow_back),
          ),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                IeumSpace.m,
                IeumSpace.m,
                IeumSpace.m,
                0,
              ),
              child: _buildStageCard(tokens, textTheme),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(IeumSpace.m),
                children: [
                  _buildStateGrid(tokens, textTheme),
                  const SizedBox(height: IeumSpace.m),
                  _buildControlsCard(textTheme),
                  const SizedBox(height: IeumSpace.m),
                  Text('Layer Builder', style: textTheme.titleMedium),
                  const SizedBox(height: IeumSpace.s),
                  VoxelAvatarBuilder(
                    layers: _avatarConfig.layers,
                    onChanged: (layers) {
                      setState(() {
                        _avatarConfig = _avatarConfig.copyWith(layers: layers);
                        _characterState = IeumCharacterState.tryOn;
                      });
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStageCard(IeumThemeTokens tokens, TextTheme textTheme) {
    return PressableBlock(
      backgroundColor: tokens.bannerBackground,
      borderColor: tokens.bannerBorder,
      padding: const EdgeInsets.all(IeumSpace.m),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Column(
                children: [
                  VoxelAvatar(
                    config: _avatarConfig,
                    size: 120,
                    state: _characterState,
                    amplitude: _amplitude,
                    enableRotateDrag: true,
                    onTap: () => setState(
                      () => _characterState = IeumCharacterState.wave,
                    ),
                  ),
                  Text(
                    'Avatar (${_characterState.name})',
                    style: textTheme.bodySmall?.copyWith(
                      color: tokens.onBannerPrimary,
                    ),
                  ),
                ],
              ),
              Column(
                children: [
                  VoxelTutor(
                    size: 120,
                    state: _characterState,
                    amplitude: _amplitude,
                    onTap: () => setState(
                      () => _characterState = IeumCharacterState.talk,
                    ),
                  ),
                  Text(
                    'Tutor (${_characterState.name})',
                    style: textTheme.bodySmall?.copyWith(
                      color: tokens.onBannerPrimary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStateGrid(IeumThemeTokens tokens, TextTheme textTheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Trigger State (§5.2)', style: textTheme.titleMedium),
        const SizedBox(height: IeumSpace.s),
        Wrap(
          spacing: IeumSpace.s,
          runSpacing: IeumSpace.s,
          children: IeumCharacterState.values.map((st) {
            final active = st == _characterState;
            return PressableBlock(
              key: ValueKey('state_${st.name}'),
              onTap: () => setState(() => _characterState = st),
              feedbackType: FeedbackType.tap,
              backgroundColor: active ? tokens.primaryAction : tokens.surface,
              borderColor: active ? tokens.primaryActionBorder : tokens.border,
              borderRadius: IeumRadius.s,
              padding: const EdgeInsets.symmetric(
                horizontal: IeumSpace.m,
                vertical: IeumSpace.s,
              ),
              child: Text(
                st.name,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: active ? tokens.onPrimaryAction : tokens.textPrimary,
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildControlsCard(TextTheme textTheme) {
    return PressableBlock(
      padding: const EdgeInsets.all(IeumSpace.m),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Amplitude Lip-Sync (${_amplitude.toStringAsFixed(2)})',
                  style: textTheme.bodyMedium,
                ),
              ),
              Switch(
                value: _reduceMotion,
                onChanged: (v) {
                  IeumFeedback.play(
                    v ? FeedbackType.toggle : FeedbackType.toggleOff,
                  );
                  setState(() => _reduceMotion = v);
                },
              ),
            ],
          ),
          Slider(
            value: _amplitude,
            onChanged: (v) => setState(() => _amplitude = v),
          ),
        ],
      ),
    );
  }
}
