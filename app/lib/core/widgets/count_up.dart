import 'package:flutter/material.dart';
import 'package:ieum_app/core/feedback/feedback_service.dart';
import 'package:ieum_app/core/motion/ieum_motion.dart';
import 'package:ieum_app/core/motion/motion_scope.dart';

class CountUp extends StatefulWidget {
  const CountUp({
    super.key,
    required this.value,
    this.style,
    this.prefix = '',
    this.suffix = '',
    this.playTick = true,
  });

  final int value;
  final TextStyle? style;
  final String prefix;
  final String suffix;
  final bool playTick;

  @override
  State<CountUp> createState() => _CountUpState();
}

class _CountUpState extends State<CountUp> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  int _fromValue = 0;
  int _lastTicked = 0;

  @override
  void initState() {
    super.initState();
    _fromValue = widget.value;
    _lastTicked = widget.value;
    _controller = AnimationController(
      vsync: this,
      duration: IeumMotion.slow,
      value: 1,
    );
  }

  @override
  void didUpdateWidget(covariant CountUp oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value == widget.value) {
      return;
    }
    _fromValue = _currentValue();
    final motion = MotionScope.of(context);
    if (motion.reduceMotion) {
      _fromValue = widget.value;
      _controller.value = 1;
      return;
    }
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  int _currentValue() {
    final eased = IeumMotion.easeOutExpo.transform(_controller.value);
    return (_fromValue + (widget.value - _fromValue) * eased).round();
  }

  @override
  Widget build(BuildContext context) {
    final motion = MotionScope.of(context);
    if (motion.reduceMotion) {
      return Text(
        '${widget.prefix}${widget.value}${widget.suffix}',
        style: widget.style,
      );
    }
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final display = _currentValue();
        if (widget.playTick &&
            _controller.isAnimating &&
            display != _lastTicked &&
            (display - _lastTicked).abs() >= 3) {
          _lastTicked = display;
          IeumFeedback.play(FeedbackType.expTick);
        }
        return Text(
          '${widget.prefix}$display${widget.suffix}',
          style: widget.style,
        );
      },
    );
  }
}
