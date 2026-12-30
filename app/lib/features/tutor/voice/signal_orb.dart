import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:ieum_app/core/motion/motion_scope.dart';
import 'package:ieum_app/core/theme/ieum_tokens.dart';
import 'package:ieum_app/features/tutor/voice/signal_orb_painter.dart';

class SignalOrb extends StatefulWidget {
  const SignalOrb({
    super.key,
    required this.orbState,
    required this.level,
    required this.stateLabel,
    required this.hintLabel,
    required this.onTap,
    this.size = 180,
    this.child,
    this.onDarkStage = false,
  });

  final OrbState orbState;
  final ValueListenable<double> level;
  final String stateLabel;
  final String hintLabel;
  final VoidCallback onTap;
  final double size;
  final Widget? child;
  final bool onDarkStage;

  @override
  State<SignalOrb> createState() => _SignalOrbState();
}

class _SignalOrbState extends State<SignalOrb>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  static const Duration _cycleDuration = Duration(milliseconds: 2400);

  late final AnimationController _controller;
  bool _appResumed = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _controller = AnimationController(
      vsync: this,
      duration: _cycleDuration,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncTicker();
  }

  @override
  void didUpdateWidget(covariant SignalOrb oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.orbState != widget.orbState) {
      _syncTicker();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _appResumed = state == AppLifecycleState.resumed;
    _syncTicker();
  }

  void _syncTicker() {
    final reduceMotion = MotionScope.of(context).reduceMotion;
    final shouldAnimate = !reduceMotion &&
        _appResumed &&
        widget.orbState != OrbState.paused &&
        widget.orbState != OrbState.offline;
    if (shouldAnimate) {
      if (!_controller.isAnimating) {
        _controller.repeat();
      }
    } else if (_controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.ieumTokens;
    final textTheme = Theme.of(context).textTheme;
    final reduceMotion = MotionScope.of(context).reduceMotion;
    final primaryColor = tokens.successFill;
    final accentColor = tokens.badgeAccent;
    final speakingColor = tokens.primaryAction;
    final mutedColor =
        widget.onDarkStage ? tokens.onBannerAccent : tokens.textSecondary;
    final labelColor =
        widget.onDarkStage ? tokens.onBannerPrimary : tokens.textPrimary;
    final hintColor =
        widget.onDarkStage ? tokens.onBannerAccent : tokens.textSecondary;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          button: true,
          liveRegion: true,
          label: '${widget.stateLabel}. ${widget.hintLabel}',
          child: GestureDetector(
            onTap: widget.onTap,
            child: RepaintBoundary(
              child: SizedBox(
                width: widget.size,
                height: widget.size,
                child: CustomPaint(
                  painter: SignalOrbPainter(
                    widget.orbState,
                    _controller,
                    widget.level,
                    primaryColor,
                    accentColor,
                    speakingColor,
                    mutedColor,
                    reduceMotion,
                  ),
                  child:
                      widget.child != null ? Center(child: widget.child) : null,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: IeumSpace.s),
        Text(
          widget.stateLabel,
          style: textTheme.titleSmall?.copyWith(
            color: labelColor,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: IeumSpace.xxs),
        Text(
          widget.hintLabel,
          textAlign: TextAlign.center,
          style: textTheme.bodySmall?.copyWith(
            color: hintColor,
          ),
        ),
      ],
    );
  }
}
