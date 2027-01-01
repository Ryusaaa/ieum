import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:ieum_app/assets/asset_catalog.dart';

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
  int _currentFrame = 0;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick);
  }

  void _syncTicker() {
    final enabled = TickerMode.valuesOf(context).enabled;
    final shouldTick =
        enabled && widget.playing && widget.frameCount > 1 && widget.fps > 0;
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
        oldWidget.playing != widget.playing ||
        oldWidget.frameCount != widget.frameCount) {
      _currentFrame = 0;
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
    final rawFrame = (elapsed.inMicroseconds * widget.fps) ~/ 1000000;
    final nextFrame = widget.loop
        ? rawFrame % widget.frameCount
        : rawFrame.clamp(0, widget.frameCount - 1);
    if (!widget.loop &&
        nextFrame >= widget.frameCount - 1 &&
        _ticker.isActive) {
      _ticker.stop();
    }
    if (nextFrame != _currentFrame && mounted) {
      setState(() => _currentFrame = nextFrame);
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final resolvedAsset = AssetCatalog.resolve(widget.assetId);
    final sheetWidth = widget.size * widget.frameCount;
    final activeFrame =
        widget.playing && widget.frameCount > 1 ? _currentFrame : 0;

    final sprite = SizedBox(
      width: widget.size,
      height: widget.size,
      child: ClipRect(
        child: OverflowBox(
          alignment: Alignment.topLeft,
          minWidth: sheetWidth,
          maxWidth: sheetWidth,
          minHeight: widget.size,
          maxHeight: widget.size,
          child: Transform.translate(
            offset: Offset(-activeFrame * widget.size, 0),
            child: Image.asset(
              resolvedAsset,
              width: sheetWidth,
              height: widget.size,
              fit: BoxFit.fill,
              gaplessPlayback: true,
              filterQuality: FilterQuality.medium,
            ),
          ),
        ),
      ),
    );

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
