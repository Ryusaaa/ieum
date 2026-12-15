import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:go_router/go_router.dart';
import 'package:ieum_app/core/motion/ieum_motion.dart';
import 'package:ieum_app/core/motion/motion_scope.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';

CustomTransitionPage<T> buildIeumTransitionPage<T>({
  required GoRouterState state,
  required Widget child,
  bool enableSwipeBack = true,
}) {
  return CustomTransitionPage<T>(
    key: state.pageKey,
    transitionDuration: IeumMotion.base,
    reverseTransitionDuration: IeumMotion.base,
    child: enableSwipeBack ? IeumSwipeBackWrapper(child: child) : child,
    transitionsBuilder: (context, animation, secondaryAnimation, pageChild) {
      final motion = MotionScope.of(context);
      if (motion.reduceMotion) {
        return FadeTransition(
          opacity: CurvedAnimation(
            parent: animation,
            curve: IeumMotion.iosStandard,
          ),
          child: pageChild,
        );
      }
      final incomingSlide = Tween<Offset>(
        begin: const Offset(1, 0),
        end: Offset.zero,
      ).animate(
        CurvedAnimation(parent: animation, curve: IeumMotion.easeOutExpo),
      );
      final outgoingParallax = Tween<Offset>(
        begin: Offset.zero,
        end: const Offset(-0.3, 0),
      ).animate(
        CurvedAnimation(
          parent: secondaryAnimation,
          curve: IeumMotion.iosStandard,
        ),
      );
      final dimOpacity = Tween<double>(begin: 0, end: 0.14).animate(
        CurvedAnimation(
          parent: secondaryAnimation,
          curve: IeumMotion.iosStandard,
        ),
      );

      return SlideTransition(
        position: outgoingParallax,
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            SlideTransition(position: incomingSlide, child: pageChild),
            IgnorePointer(
              child: FadeTransition(
                opacity: dimOpacity,
                child: const ColoredBox(color: IeumColors.indigoRight),
              ),
            ),
          ],
        ),
      );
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
