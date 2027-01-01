import 'package:flutter/material.dart';
import 'package:ieum_app/core/l10n/ieum_l10n.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';
import 'package:ieum_app/features/avatar/avatar_state.dart';
import 'package:ieum_app/features/avatar/voxel_tutor.dart';

class TutorEmptyState extends StatelessWidget {
  const TutorEmptyState({
    super.key,
    required this.l10n,
    required this.characterState,
    required this.amplitude,
    required this.onWakeTutor,
    required this.onSelectStarter,
  });

  static const double _heroTutorSize = 96;
  static const double _starterMinHeight = 56;

  final IeumL10n l10n;
  final IeumCharacterState characterState;
  final double amplitude;
  final VoidCallback onWakeTutor;
  final ValueChanged<String> onSelectStarter;

  @override
  Widget build(BuildContext context) {
    final tokens = context.ieumTokens;
    final textTheme = Theme.of(context).textTheme;
    final starters = l10n.tutorStarterItems;

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: IeumSpace.l,
            vertical: IeumSpace.m,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: (constraints.maxHeight - IeumSpace.xl)
                  .clamp(0, double.infinity),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: VoxelTutor(
                    size: _heroTutorSize,
                    state: characterState,
                    amplitude: amplitude,
                    onTap: onWakeTutor,
                  ),
                ),
                const SizedBox(height: IeumSpace.s),
                Text(
                  l10n.tutorEmptyHeading,
                  textAlign: TextAlign.center,
                  style: textTheme.titleLarge?.copyWith(
                    color: tokens.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: IeumSpace.xs),
                Text(
                  l10n.tutorEmptySubheading,
                  textAlign: TextAlign.center,
                  style: textTheme.bodyMedium?.copyWith(
                    color: tokens.textSecondary,
                  ),
                ),
                const SizedBox(height: IeumSpace.l),
                for (final item in starters)
                  InkWell(
                    onTap: () => onSelectStarter(item.prompt),
                    child: Container(
                      constraints: const BoxConstraints(
                        minHeight: _starterMinHeight,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: IeumSpace.xs,
                        vertical: IeumSpace.s,
                      ),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: tokens.border),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            item.title,
                            style: textTheme.bodyMedium?.copyWith(
                              color: tokens.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: IeumSpace.xxs),
                          Text(
                            item.subtitle,
                            style: textTheme.bodySmall?.copyWith(
                              color: tokens.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
