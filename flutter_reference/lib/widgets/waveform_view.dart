import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../utils/format_utils.dart';

class WaveformView extends StatefulWidget {
  final List<double> bars;
  final double durationSec;
  final double startSec;
  final double endSec;
  final double? playheadSec;
  final double zoom;
  final bool interactive;
  final void Function(double startSec, double endSec)? onRangeChanged;
  final double height;

  const WaveformView({
    super.key,
    required this.bars,
    required this.durationSec,
    required this.startSec,
    required this.endSec,
    this.playheadSec,
    this.zoom = 1.0,
    this.interactive = true,
    this.onRangeChanged,
    this.height = 190,
  });

  @override
  State<WaveformView> createState() => _WaveformViewState();
}

class _WaveformViewState extends State<WaveformView> {
  String? _activeHandle;

  void _updateHandle(double localX, double trackWidth, String handle) {
    if (!widget.interactive || widget.onRangeChanged == null || trackWidth <= 0) {
      return;
    }
    final safeDuration = max(1.0, widget.durationSec);
    final minGap = min(2.0, safeDuration * 0.08).clamp(0.5, 2.0);
    final ratio = (localX / trackWidth).clamp(0.0, 1.0);
    final sec = (ratio * safeDuration);

    if (handle == 'start') {
      final nextStart = sec.clamp(0.0, max(0.0, widget.endSec - minGap));
      widget.onRangeChanged!(
        double.parse(nextStart.toStringAsFixed(1)),
        widget.endSec,
      );
    } else {
      final nextEnd = sec.clamp(min(safeDuration, widget.startSec + minGap), safeDuration);
      widget.onRangeChanged!(
        widget.startSec,
        double.parse(nextEnd.toStringAsFixed(1)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final safeDuration = max(1.0, widget.durationSec);
    final startFrac = (widget.startSec / safeDuration).clamp(0.0, 1.0);
    final endFrac = (widget.endSec / safeDuration).clamp(startFrac, 1.0);
    final playheadFrac = widget.playheadSec != null
        ? (widget.playheadSec! / safeDuration).clamp(0.0, 1.0)
        : null;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withValues(alpha: 0.3)
                : const Color(0xFF5B339B).withValues(alpha: 0.07),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final trackWidth = max(constraints.maxWidth, constraints.maxWidth * widget.zoom);
          final startX = startFrac * trackWidth;
          final endX = endFrac * trackWidth;

          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: trackWidth,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Top time markers
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8, left: 2, right: 2),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [0.0, 0.25, 0.5, 0.75, 1.0].map((mark) {
                        return Text(
                          formatDuration(
                            Duration(milliseconds: (safeDuration * mark * 1000).round()),
                          ),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: palette.muted,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        );
                      }).toList(),
                    ),
                  ),

                  // Waveform track + overlays + handles
                  SizedBox(
                    height: widget.height,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onHorizontalDragStart: widget.interactive
                            ? (details) {
                                final dx = details.localPosition.dx;
                                final distStart = (dx - startX).abs();
                                final distEnd = (dx - endX).abs();
                                _activeHandle = distStart <= distEnd ? 'start' : 'end';
                                _updateHandle(dx, trackWidth, _activeHandle!);
                              }
                            : null,
                        onHorizontalDragUpdate: widget.interactive
                            ? (details) {
                                if (_activeHandle != null) {
                                  _updateHandle(
                                    details.localPosition.dx,
                                    trackWidth,
                                    _activeHandle!,
                                  );
                                }
                              }
                            : null,
                        onHorizontalDragEnd: (_) => _activeHandle = null,
                        onTapDown: widget.interactive
                            ? (details) {
                                final dx = details.localPosition.dx;
                                final distStart = (dx - startX).abs();
                                final distEnd = (dx - endX).abs();
                                _updateHandle(
                                  dx,
                                  trackWidth,
                                  distStart <= distEnd ? 'start' : 'end',
                                );
                              }
                            : null,
                        child: Stack(
                          children: [
                            // Background track
                            Positioned.fill(
                              child: Container(
                                color: isDark
                                    ? const Color(0xFF15111E)
                                    : const Color(0xFFF6F1FC),
                              ),
                            ),

                            // Selected gradient band
                            Positioned(
                              left: startX,
                              width: max(0.0, endX - startX),
                              top: 0,
                              bottom: 0,
                              child: Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      palette.primary.withValues(alpha: 0.14),
                                      palette.secondary.withValues(alpha: 0.14),
                                    ],
                                  ),
                                  border: Border.symmetric(
                                    horizontal: BorderSide(
                                      color: palette.primary.withValues(alpha: 0.55),
                                      width: 2,
                                    ),
                                  ),
                                ),
                              ),
                            ),

                            // Bars
                            Positioned.fill(
                              child: CustomPaint(
                                painter: _WaveformBarsPainter(
                                  bars: widget.bars,
                                  startFrac: startFrac,
                                  endFrac: endFrac,
                                  playheadFrac: playheadFrac,
                                  primary: palette.primary,
                                  secondary: palette.secondary,
                                  inactive: palette.waveInactive,
                                ),
                              ),
                            ),

                            // Dimmed excluded left zone
                            if (startX > 0)
                              Positioned(
                                left: 0,
                                width: startX,
                                top: 0,
                                bottom: 0,
                                child: IgnorePointer(
                                  child: Container(color: palette.waveExcludedOverlay),
                                ),
                              ),

                            // Dimmed excluded right zone
                            if (endX < trackWidth)
                              Positioned(
                                left: endX,
                                right: 0,
                                top: 0,
                                bottom: 0,
                                child: IgnorePointer(
                                  child: Container(color: palette.waveExcludedOverlay),
                                ),
                              ),

                            // Playhead line
                            if (playheadFrac != null)
                              Positioned(
                                left: (playheadFrac * trackWidth) - 1.25,
                                top: 0,
                                bottom: 0,
                                child: IgnorePointer(
                                  child: Container(
                                    width: 2.5,
                                    color: isDark ? Colors.white : palette.ink,
                                  ),
                                ),
                              ),

                            // Start handle (purple)
                            if (widget.interactive)
                              _buildHandle(
                                x: startX,
                                trackWidth: trackWidth,
                                color: palette.primary,
                                iconColor: isDark ? const Color(0xFF181026) : Colors.white,
                              ),

                            // End handle (pink)
                            if (widget.interactive)
                              _buildHandle(
                                x: endX,
                                trackWidth: trackWidth,
                                color: palette.secondary,
                                iconColor: isDark ? const Color(0xFF230E1A) : Colors.white,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHandle({
    required double x,
    required double trackWidth,
    required Color color,
    required Color iconColor,
  }) {
    final double left =
        (x - 16).clamp(0.0, max(0.0, trackWidth - 32)).toDouble();
    return Positioned(
      left: left,
      top: 0,
      bottom: 0,
      width: 32,
      child: IgnorePointer(
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 3,
              color: color,
            ),
            Container(
              width: 26,
              height: 46,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: color.withValues(alpha: 0.4),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Icon(
                Icons.drag_indicator_rounded,
                color: iconColor,
                size: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WaveformBarsPainter extends CustomPainter {
  final List<double> bars;
  final double startFrac;
  final double endFrac;
  final double? playheadFrac;
  final Color primary;
  final Color secondary;
  final Color inactive;

  _WaveformBarsPainter({
    required this.bars,
    required this.startFrac,
    required this.endFrac,
    required this.playheadFrac,
    required this.primary,
    required this.secondary,
    required this.inactive,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (bars.isEmpty) return;
    final count = bars.length;
    final slotWidth = size.width / count;
    final barWidth = max(2.2, slotWidth * 0.56);
    final centerY = size.height / 2;

    for (var i = 0; i < count; i++) {
      final frac = i / max(1, count - 1);
      final inSelection = frac >= startFrac && frac <= endFrac;
      final isPlayed = playheadFrac != null && inSelection && frac <= playheadFrac!;
      final barHeight = max(12.0, bars[i] * size.height * 0.8);

      final paint = Paint()..style = PaintingStyle.fill;
      if (isPlayed) {
        paint.color = secondary;
      } else if (inSelection) {
        final t = (endFrac - startFrac) > 0
            ? ((frac - startFrac) / (endFrac - startFrac)).clamp(0.0, 1.0)
            : 0.0;
        paint.color = Color.lerp(primary, secondary, t) ?? primary;
      } else {
        paint.color = inactive;
      }

      final x = i * slotWidth + (slotWidth - barWidth) / 2;
      final rrect = RRect.fromRectAndRadius(
        Rect.fromLTWH(x, centerY - barHeight / 2, barWidth, barHeight),
        Radius.circular(barWidth / 2),
      );
      canvas.drawRRect(rrect, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _WaveformBarsPainter oldDelegate) {
    return oldDelegate.startFrac != startFrac ||
        oldDelegate.endFrac != endFrac ||
        oldDelegate.playheadFrac != playheadFrac ||
        oldDelegate.bars != bars ||
        oldDelegate.primary != primary ||
        oldDelegate.secondary != secondary;
  }
}
