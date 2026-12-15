import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:ieum_app/core/feedback/feedback_service.dart';
import 'package:ieum_app/core/motion/ieum_motion.dart';
import 'package:ieum_app/core/motion/motion_scope.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';

Future<T?> showIeumSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  double initialDetent = 0.52,
  double fullDetent = 0.88,
}) {
  IeumFeedback.play(FeedbackType.open);
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: IeumColors.scrim,
    builder: (sheetContext) => IeumSheet(
      initialDetent: initialDetent,
      fullDetent: fullDetent,
      child: builder(sheetContext),
    ),
  );
}

class IeumSheet extends StatefulWidget {
  const IeumSheet({
    super.key,
    required this.child,
    this.initialDetent = 0.52,
    this.fullDetent = 0.88,
  });

  final Widget child;
  final double initialDetent;
  final double fullDetent;

  @override
  State<IeumSheet> createState() => _IeumSheetState();
}

class _IeumSheetState extends State<IeumSheet>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fraction;
  static const double _dismissThreshold = 0.28;
  static const double _maxElasticOvershoot = 0.94;
  static const double _rubberBandFactor = 0.35;

  @override
  void initState() {
    super.initState();
    _fraction = AnimationController.unbounded(
      vsync: this,
      value: widget.initialDetent,
    );
  }

  @override
  void dispose() {
    _fraction.dispose();
    super.dispose();
  }

  void _snapTo(double target, {double velocity = 0}) {
    final motion = MotionScope.of(context);
    if (motion.reduceMotion) {
      _fraction.value = target;
      return;
    }
    final simulation = SpringSimulation(
      IeumMotion.smooth,
      _fraction.value,
      target,
      velocity,
    );
    _fraction.animateWith(simulation);
  }

  void _handleDragUpdate(DragUpdateDetails details, double maxHeight) {
    final delta = -(details.primaryDelta ?? 0) / maxHeight;
    var next = _fraction.value + delta;
    if (next > widget.fullDetent) {
      final excess = next - widget.fullDetent;
      next = (widget.fullDetent + excess * _rubberBandFactor).clamp(
        widget.fullDetent,
        _maxElasticOvershoot,
      );
    } else if (next < _dismissThreshold) {
      next = next.clamp(0.12, widget.fullDetent);
    }
    _fraction.value = next;
  }

  void _handleDragEnd(DragEndDetails details, double maxHeight) {
    final velocity = -(details.primaryVelocity ?? 0) / maxHeight;
    if (_fraction.value < _dismissThreshold || velocity < -1.4) {
      IeumFeedback.play(FeedbackType.close);
      Navigator.of(context).maybePop();
      return;
    }
    final midpoint = (widget.initialDetent + widget.fullDetent) / 2;
    final target = (velocity > 0.6 || _fraction.value >= midpoint)
        ? widget.fullDetent
        : widget.initialDetent;
    _snapTo(target, velocity: velocity);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxHeight = constraints.maxHeight;
        return AnimatedBuilder(
          animation: _fraction,
          builder: (context, child) {
            final currentHeight = (maxHeight * _fraction.value).clamp(
              140.0,
              maxHeight * _maxElasticOvershoot,
            );
            return Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                height: currentHeight,
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: IeumColors.paper,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(IeumRadius.l),
                  ),
                  border: Border(
                    top: BorderSide(color: IeumColors.sand, width: 2),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: IeumColors.softShadow,
                      offset: Offset(0, -6),
                      blurRadius: 18,
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onVerticalDragUpdate: (d) =>
                          _handleDragUpdate(d, maxHeight),
                      onVerticalDragEnd: (d) => _handleDragEnd(d, maxHeight),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: IeumSpace.m,
                        ),
                        child: Center(
                          child: Container(
                            width: 44,
                            height: 5,
                            decoration: BoxDecoration(
                              color: IeumColors.sand,
                              borderRadius:
                                  BorderRadius.circular(IeumRadius.pill),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(child: child!),
                  ],
                ),
              ),
            );
          },
          child: widget.child,
        );
      },
    );
  }
}
