import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ieum_app/assets/asset_catalog.dart';
import 'package:ieum_app/core/feedback/feedback_service.dart';
import 'package:ieum_app/core/l10n/ieum_l10n.dart';
import 'package:ieum_app/core/motion/motion_scope.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';
import 'package:ieum_app/core/widgets/sprite_sheet_player.dart';
import 'package:ieum_app/routing/app_router.dart';

class IeumBottomNav extends StatefulWidget {
  const IeumBottomNav({
    super.key,
    required this.currentIndex,
    required this.l10n,
    this.onBeforeNavigate,
  });

  final int currentIndex;
  final IeumL10n l10n;
  final VoidCallback? onBeforeNavigate;

  @override
  State<IeumBottomNav> createState() => _IeumBottomNavState();
}

class _IeumBottomNavState extends State<IeumBottomNav>
    with SingleTickerProviderStateMixin {
  static const Duration _slideDuration = IeumMotionTokens.normal;
  static const double _barHeight = 72;
  static const double _indicatorAccentHeight = 3;
  static const double _indicatorAccentWidth = 28;
  static const double _iconSize = 32;
  static int _lastActiveIndex = 0;

  static const List<String> _routes = [
    IeumRoutes.home,
    IeumRoutes.flashcards,
    IeumRoutes.topik,
    IeumRoutes.tutor,
    IeumRoutes.profile,
  ];

  late final AnimationController _slideController;
  late Animation<double> _positionAnim;
  bool _startedInitialSlide = false;

  @override
  void initState() {
    super.initState();
    final clampedStart = _lastActiveIndex.clamp(0, _routes.length - 1);
    final clampedEnd = widget.currentIndex.clamp(0, _routes.length - 1);
    _slideController = AnimationController(
      vsync: this,
      duration: _slideDuration,
    );
    _positionAnim = Tween<double>(
      begin: clampedStart.toDouble(),
      end: clampedEnd.toDouble(),
    ).animate(
      CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_startedInitialSlide) {
      return;
    }
    _startedInitialSlide = true;
    final clampedEnd = widget.currentIndex.clamp(0, _routes.length - 1);
    final systemDisabled =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (systemDisabled || _lastActiveIndex == clampedEnd) {
      _slideController.value = 1;
    } else {
      _slideController.forward(from: 0);
    }
    _lastActiveIndex = clampedEnd;
  }

  @override
  void didUpdateWidget(covariant IeumBottomNav oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentIndex != widget.currentIndex) {
      final from = _positionAnim.value;
      final to = widget.currentIndex.clamp(0, _routes.length - 1).toDouble();
      _positionAnim = Tween<double>(begin: from, end: to).animate(
        CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic),
      );
      final systemDisabled =
          MediaQuery.maybeDisableAnimationsOf(context) ?? false;
      if (systemDisabled) {
        _slideController.value = 1;
      } else {
        _slideController.forward(from: 0);
      }
      _lastActiveIndex = widget.currentIndex.clamp(0, _routes.length - 1);
    }
  }

  @override
  void dispose() {
    _slideController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.ieumTokens;
    final l10n = widget.l10n;
    final items = [
      (
        label: l10n.navHome,
        assetId: 'ui.icon.nav_home',
        spriteId: 'sprite.v04.ui_nav_home_active',
      ),
      (
        label: l10n.navStudy,
        assetId: 'ui.icon.nav_study',
        spriteId: 'sprite.v04.ui_nav_learn_active',
      ),
      (
        label: l10n.navTopik,
        assetId: 'ui.icon.nav_topik',
        spriteId: 'sprite.v04.ui_nav_topik_active',
      ),
      (
        label: l10n.navTutor,
        assetId: 'ui.icon.nav_tutor',
        spriteId: 'sprite.v04.ui_nav_tutor_active',
      ),
      (
        label: l10n.navProfile,
        assetId: 'ui.icon.nav_profile',
        spriteId: 'sprite.v04.ui_nav_profile_active',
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
          height: _barHeight,
          decoration: BoxDecoration(
            color: tokens.surface,
            borderRadius: BorderRadius.circular(IeumRadius.l),
            border: Border.all(
              color: tokens.border,
              width: tokens.cardBorderWidth,
            ),
            boxShadow: IeumShadows.floatingNav,
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final slotWidth = constraints.maxWidth / items.length;
              return RepaintBoundary(
                child: Stack(
                  children: [
                    AnimatedBuilder(
                      animation: _positionAnim,
                      builder: (context, _) {
                        final left =
                            (_positionAnim.value * slotWidth) + IeumSpace.xs;
                        return Positioned(
                          left: left,
                          top: IeumSpace.xs,
                          bottom: IeumSpace.xs,
                          width: (slotWidth - IeumSpace.xs * 2).clamp(
                            0.0,
                            constraints.maxWidth,
                          ),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: tokens.surfaceMuted,
                              borderRadius: BorderRadius.circular(IeumRadius.m),
                              border: Border.all(
                                color: tokens.border,
                                width: tokens.cardBorderWidth,
                              ),
                            ),
                            child: Align(
                              alignment: Alignment.bottomCenter,
                              child: Container(
                                height: _indicatorAccentHeight,
                                width: _indicatorAccentWidth,
                                margin: const EdgeInsets.only(
                                  bottom: IeumSpace.xxs,
                                ),
                                decoration: BoxDecoration(
                                  color: tokens.primaryAction,
                                  borderRadius:
                                      BorderRadius.circular(IeumRadius.pill),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    Row(
                      children: List.generate(items.length, (idx) {
                        final active = idx == widget.currentIndex;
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
                                widget.onBeforeNavigate?.call();
                                IeumFeedback.play(FeedbackType.tab);
                                context.go(_routes[idx]);
                              },
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  AnimatedContainer(
                                    duration: MotionScope.of(context).duration(
                                      _slideDuration,
                                    ),
                                    curve: Curves.easeOutCubic,
                                    transform: Matrix4.translationValues(
                                      0,
                                      active ? -IeumSpace.xxs : 0,
                                      0,
                                    ),
                                    child: active
                                        ? SpriteSheetPlayer(
                                            assetId: item.spriteId,
                                            frameCount: 6,
                                            fps: 12,
                                            loop: false,
                                            playing: true,
                                            size: _iconSize,
                                          )
                                        : Image.asset(
                                            AssetCatalog.resolve(item.assetId),
                                            width: _iconSize,
                                            height: _iconSize,
                                            cacheWidth: 96,
                                            cacheHeight: 96,
                                          ),
                                  ),
                                  const SizedBox(height: IeumSpace.xxs),
                                  Text(
                                    item.label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontFamily: IeumTypography.uiFontFamily,
                                      fontSize: IeumTypography.labelSize,
                                      fontWeight: active
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      color: active
                                          ? tokens.textPrimary
                                          : tokens.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
