import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ieum_app/assets/asset_catalog.dart';
import 'package:ieum_app/core/feedback/feedback_service.dart';
import 'package:ieum_app/core/l10n/ieum_l10n.dart';
import 'package:ieum_app/core/motion/ieum_motion.dart';
import 'package:ieum_app/core/motion/motion_scope.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';
import 'package:ieum_app/routing/app_router.dart';

class IeumBottomNav extends StatelessWidget {
  const IeumBottomNav({
    super.key,
    required this.currentIndex,
    required this.l10n,
  });

  final int currentIndex;
  final IeumL10n l10n;

  static const List<String> _routes = [
    IeumRoutes.home,
    IeumRoutes.flashcards,
    IeumRoutes.topik,
    IeumRoutes.tutor,
    IeumRoutes.profile,
  ];

  @override
  Widget build(BuildContext context) {
    final motion = MotionScope.of(context);
    final items = [
      (
        label: l10n.navHome,
        assetId: 'world.learning_objects.learning_path_node',
      ),
      (
        label: l10n.navStudy,
        assetId: 'world.learning_objects.srs_flashcard',
      ),
      (
        label: l10n.navTopik,
        assetId: 'world.topik_objects.topik_timer_target',
      ),
      (
        label: l10n.navTutor,
        assetId: 'world.learning_objects.tutor_chat_bubble',
      ),
      (
        label: l10n.navProfile,
        assetId: 'characters.avatar_preset_01',
      ),
    ];

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          IeumSpace.m,
          IeumSpace.xs,
          IeumSpace.m,
          IeumSpace.s,
        ),
        child: Container(
          height: 68,
          decoration: BoxDecoration(
            color: IeumColors.paper,
            borderRadius: BorderRadius.circular(IeumRadius.l),
            border: Border.all(color: IeumColors.sand, width: 1.5),
            boxShadow: const [
              BoxShadow(
                color: IeumColors.softShadow,
                offset: Offset(0, 4),
                blurRadius: 12,
              ),
            ],
          ),
          child: Row(
            children: List.generate(items.length, (idx) {
              final active = idx == currentIndex;
              final item = items[idx];
              return Expanded(
                child: Semantics(
                  button: true,
                  selected: active,
                  label: item.label,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      if (active) {
                        return;
                      }
                      IeumFeedback.play(FeedbackType.tab);
                      context.go(_routes[idx]);
                    },
                    child: AnimatedContainer(
                      duration: motion.duration(IeumMotion.quick),
                      curve: motion.curve(IeumMotion.easeOutExpo),
                      margin: const EdgeInsets.all(IeumSpace.xs),
                      decoration: BoxDecoration(
                        color: active ? IeumColors.cream : Colors.transparent,
                        borderRadius: BorderRadius.circular(IeumRadius.m),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AnimatedSlide(
                            duration: motion.duration(IeumMotion.quick),
                            curve: motion.curve(IeumMotion.easeOutExpo),
                            offset:
                                active ? const Offset(0, -0.15) : Offset.zero,
                            child: Image.asset(
                              AssetCatalog.resolve(item.assetId),
                              width: 26,
                              height: 26,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            item.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: IeumTypography.uiFontFamily,
                              fontSize: 11,
                              fontWeight:
                                  active ? FontWeight.w700 : FontWeight.w500,
                              color: IeumColors.indigoDeep,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
