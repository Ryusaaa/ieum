import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:ieum_app/assets/asset_catalog.dart';
import 'package:ieum_app/core/motion/motion_scope.dart';

class SpriteSheetPlayer extends StatefulWidget {
  const SpriteSheetPlayer({
    super.key,
    required this.assetId,
    this.frameCount = 4,
    this.fps = 6,
    this.loop = true,
    this.playing = true,
    this.size = 48,
    this.semanticLabel,
  });

  final String assetId;
  final int frameCount;
  final int fps;
  final bool loop;
  final bool playing;
  final double size;
  final String? semanticLabel;

  @override
  State<SpriteSheetPlayer> createState() => _SpriteSheetPlayerState();
}

class _SpriteSheetPlayerState extends State<SpriteSheetPlayer>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  double _exactFrame = 0;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick);
  }

  void _syncTicker() {
    final reduce = MotionScope.of(context).reduceMotion;
    final shouldTick = widget.playing && !reduce;
    if (shouldTick && !_ticker.isActive) {
      _ticker.start();
    } else if (!shouldTick && _ticker.isActive) {
      _ticker.stop();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncTicker();
  }

  @override
  void didUpdateWidget(SpriteSheetPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.assetId != widget.assetId ||
        oldWidget.playing != widget.playing) {
      _exactFrame = 0;
      if (_ticker.isActive) {
        _ticker.stop();
      }
    }
    _syncTicker();
  }

  void _onTick(Duration elapsed) {
    if (!widget.playing || widget.fps <= 0 || widget.frameCount <= 1) {
      return;
    }
    final rawFrame = (elapsed.inMicroseconds * widget.fps) / 1000000.0;
    final nextFrame = widget.loop
        ? rawFrame % widget.frameCount
        : rawFrame.clamp(0.0, (widget.frameCount - 1).toDouble());
    if (!widget.loop &&
        nextFrame >= widget.frameCount - 1 &&
        _ticker.isActive) {
      _ticker.stop();
    }
    if (mounted) {
      setState(() => _exactFrame = nextFrame);
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  Widget _buildFrameSlice(
    String resolvedAsset,
    double sheetWidth,
    int frameIndex, {
    double? opacity,
  }) {
    return ClipRect(
      child: OverflowBox(
        alignment: Alignment.topLeft,
        minWidth: sheetWidth,
        maxWidth: sheetWidth,
        minHeight: widget.size,
        maxHeight: widget.size,
        child: Transform.translate(
          offset: Offset(-frameIndex * widget.size, 0),
          child: Image.asset(
            resolvedAsset,
            width: sheetWidth,
            height: widget.size,
            fit: BoxFit.fill,
            gaplessPlayback: true,
            filterQuality: FilterQuality.medium,
            opacity: opacity == null
                ? null
                : AlwaysStoppedAnimation<double>(opacity),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final reduce = MotionScope.of(context).reduceMotion;
    final resolvedAsset = AssetCatalog.resolve(widget.assetId);
    final sheetWidth = widget.size * widget.frameCount;

    late final Widget sprite;
    if (reduce || !widget.playing || widget.frameCount <= 1) {
      final activeFrame =
          reduce && !widget.loop && widget.playing && widget.frameCount > 1
              ? widget.frameCount - 1
              : 0;
      sprite = SizedBox(
        width: widget.size,
        height: widget.size,
        child: _buildFrameSlice(resolvedAsset, sheetWidth, activeFrame),
      );
    } else {
      final frameA = _exactFrame.floor() % widget.frameCount;
      final rawFrac = _exactFrame - _exactFrame.floor();
      final blend = rawFrac * rawFrac * (3.0 - 2.0 * rawFrac);
      final frameB = widget.loop
          ? (frameA + 1) % widget.frameCount
          : (frameA + 1).clamp(0, widget.frameCount - 1);
      sprite = SizedBox(
        width: widget.size,
        height: widget.size,
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            _buildFrameSlice(resolvedAsset, sheetWidth, frameA),
            if (frameB != frameA && blend > 0.01)
              _buildFrameSlice(
                resolvedAsset,
                sheetWidth,
                frameB,
                opacity: blend,
              ),
          ],
        ),
      );
    }

    if (widget.semanticLabel == null) {
      return sprite;
    }
    return Semantics(
      label: widget.semanticLabel,
      image: true,
      child: sprite,
    );
  }
}
