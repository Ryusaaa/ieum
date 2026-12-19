import 'package:flutter/material.dart';
import 'package:ieum_app/core/motion/ieum_motion.dart';
import 'package:ieum_app/core/motion/motion_scope.dart';

class StaggerIn extends StatefulWidget {
  const StaggerIn({
    super.key,
    required this.child,
    this.index = 0,
    this.offsetY = 12,
  });

  final Widget child;
  final int index;
  final double offsetY;

  @override
  State<StaggerIn> createState() => _StaggerInState();
}

class _StaggerInState extends State<StaggerIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  Animation<double>? _progress;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) {
      return;
    }
    _initialized = true;
    final motion = MotionScope.of(context);
    if (motion.reduceMotion) {
      _controller.value = 1;
      _progress = _controller;
      return;
    }
    final delayMs =
        (widget.index.clamp(0, 12)) * IeumMotion.stagger.inMilliseconds;
    final totalMs = delayMs + IeumMotion.base.inMilliseconds;
    _controller.duration = Duration(milliseconds: totalMs);
    final start = totalMs == 0 ? 0.0 : delayMs / totalMs;
    _progress = CurvedAnimation(
      parent: _controller,
      curve: Interval(start, 1, curve: IeumMotion.easeOutExpo),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final motion = MotionScope.of(context);
    if (motion.reduceMotion) {
      return widget.child;
    }
    final animation = _progress ?? _controller;
    return FadeTransition(
      opacity: animation,
      child: AnimatedBuilder(
        animation: animation,
        builder: (context, child) {
          final t = animation.value;
          return Transform.translate(
            offset: Offset(0, widget.offsetY * (1 - t)),
            child: child,
          );
        },
        child: widget.child,
      ),
    );
  }
}
