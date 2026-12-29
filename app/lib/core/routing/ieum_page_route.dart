import 'package:animations/animations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:go_router/go_router.dart';
import 'package:ieum_app/core/motion/ieum_motion.dart';
import 'package:ieum_app/core/motion/motion_scope.dart';

enum IeumTransitionKind { fadeThrough, sharedAxisX, sharedAxisZ }

CustomTransitionPage<T> buildIeumTransitionPage<T>({
  required GoRouterState state,
  required Widget child,
  bool enableSwipeBack = true,
  IeumTransitionKind transitionKind = IeumTransitionKind.sharedAxisX,
}) {
  final isTabTransition = transitionKind == IeumTransitionKind.fadeThrough;
  return CustomTransitionPage<T>(
    key: state.pageKey,
    transitionDuration: Duration(milliseconds: isTabTransition ? 220 : 260),
    reverseTransitionDuration:
        Duration(milliseconds: isTabTransition ? 180 : 220),
    child: enableSwipeBack ? IeumSwipeBackWrapper(child: child) : child,
    transitionsBuilder: (context, animation, secondaryAnimation, pageChild) {
      if (IeumMotion.isReduced(context)) {
        return FadeTransition(
          opacity: animation,
          child: pageChild,
        );
      }
      final scaffoldBg = Theme.of(context).scaffoldBackgroundColor;
      return switch (transitionKind) {
        IeumTransitionKind.fadeThrough => FadeTransition(
            opacity: CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            ),
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.014),
                end: Offset.zero,
              ).animate(
                CurvedAnimation(
                  parent: animation,
                  curve: Curves.easeOutCubic,
                ),
              ),
              child: pageChild,
            ),
          ),
        IeumTransitionKind.sharedAxisZ => SharedAxisTransition(
            animation: animation,
            secondaryAnimation: secondaryAnimation,
            transitionType: SharedAxisTransitionType.scaled,
            fillColor: scaffoldBg,
            child: pageChild,
          ),
        IeumTransitionKind.sharedAxisX => SharedAxisTransition(
            animation: animation,
            secondaryAnimation: secondaryAnimation,
            transitionType: SharedAxisTransitionType.horizontal,
            fillColor: scaffoldBg,
            child: pageChild,
          ),
      };
    },
  );
}

class IeumSwipeBackWrapper extends StatefulWidget {
  const IeumSwipeBackWrapper({super.key, required this.child});

  final Widget child;

  @override
  State<IeumSwipeBackWrapper> createState() => _IeumSwipeBackWrapperState();
}

class _IeumSwipeBackWrapperState extends State<IeumSwipeBackWrapper>
    with SingleTickerProviderStateMixin {
  static const double _edgeHitWidth = 28;
  static const double _popFraction = 0.35;
  static const double _popVelocity = 420;

  late final AnimationController _dragOffset;
  bool _tracking = false;

  @override
  void initState() {
    super.initState();
    _dragOffset = AnimationController.unbounded(vsync: this, value: 0);
  }

  @override
  void dispose() {
    _dragOffset.dispose();
    super.dispose();
  }

  void _onDragStart(DragStartDetails details) {
    final router = GoRouter.maybeOf(context);
    final canPop = router?.canPop() ?? Navigator.of(context).canPop();
    if (!canPop || details.localPosition.dx > _edgeHitWidth) {
      _tracking = false;
      return;
    }
    _tracking = true;
    _dragOffset.stop();
  }

  void _onDragUpdate(DragUpdateDetails details) {
    if (!_tracking) {
      return;
    }
    final width = MediaQuery.sizeOf(context).width;
    final next = (_dragOffset.value + (details.primaryDelta ?? 0)).clamp(
      0.0,
      width,
    );
    _dragOffset.value = next;
  }

  void _onDragEnd(DragEndDetails details) {
    if (!_tracking) {
      return;
    }
    _tracking = false;
    final width = MediaQuery.sizeOf(context).width;
    final vx = details.primaryVelocity ?? 0;
    final shouldPop =
        _dragOffset.value >= width * _popFraction || vx >= _popVelocity;
    if (shouldPop) {
      _dragOffset.value = 0;
      final router = GoRouter.maybeOf(context);
      if (router != null && router.canPop()) {
        router.pop();
      } else {
        Navigator.of(context).maybePop();
      }
      return;
    }
    final motion = MotionScope.of(context);
    if (motion.reduceMotion) {
      _dragOffset.value = 0;
      return;
    }
    final spring = SpringSimulation(
      IeumMotion.snappy,
      _dragOffset.value,
      0,
      vx,
    );
    _dragOffset.animateWith(spring);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onHorizontalDragStart: _onDragStart,
      onHorizontalDragUpdate: _onDragUpdate,
      onHorizontalDragEnd: _onDragEnd,
      child: AnimatedBuilder(
        animation: _dragOffset,
        builder: (context, child) {
          if (_dragOffset.value == 0) {
            return child!;
          }
          return Transform.translate(
            offset: Offset(_dragOffset.value, 0),
            child: child,
          );
        },
        child: widget.child,
      ),
    );
  }
}
