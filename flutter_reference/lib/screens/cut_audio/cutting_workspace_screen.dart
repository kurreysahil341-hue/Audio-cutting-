import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import '../../i18n/app_strings.dart';
import '../../services/audio_preview_service.dart';
import '../../services/audio_processing_service.dart';
import '../../services/device_audio_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/format_utils.dart';
import '../../widgets/app_top_header.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/waveform_view.dart';
import 'cut_result_screen.dart';

class CuttingWorkspaceScreen extends StatefulWidget {
  final bool isHindi;
  final DeviceAudioTrack sourceTrack;
  final String saveLocationId;
  final VoidCallback onClipSaved;
  final ValueChanged<File> onSetRingtoneForFile;

  const CuttingWorkspaceScreen({
    super.key,
    required this.isHindi,
    required this.sourceTrack,
    required this.saveLocationId,
    required this.onClipSaved,
    required this.onSetRingtoneForFile,
  });

  @override
  State<CuttingWorkspaceScreen> createState() => _CuttingWorkspaceScreenState();
}

class _CuttingWorkspaceScreenState extends State<CuttingWorkspaceScreen> {
  final AudioProcessingService _processor = AudioProcessingService();
  final AudioPreviewService _preview = AudioPreviewService();
  StreamSubscription<Duration>? _posSub;
  StreamSubscription<PlayerState>? _stateSub;

  late List<double> _waveformBars;
  late double _totalSec;
  late double _startSec;
  late double _endSec;
  double _zoom = 1.0;
  double? _playheadSec;
  bool _isPlaying = false;
  bool _trimming = false;

  @override
  void initState() {
    super.initState();
    _totalSec = max(1.0, widget.sourceTrack.durationMs / 1000.0);
    _startSec = double.parse((_totalSec * 0.2).toStringAsFixed(1));
    _endSec = double.parse((_totalSec * 0.72).toStringAsFixed(1));
    if (_endSec <= _startSec) {
      _startSec = 0;
      _endSec = _totalSec;
    }
    _waveformBars = generateWaveformBars(widget.sourceTrack.filePath, count: 60);

    _posSub = _preview.positionStream.listen((pos) {
      if (!mounted || !_isPlaying) return;
      final sec = pos.inMilliseconds / 1000.0;
      setState(() => _playheadSec = sec);
      if (sec >= _endSec) {
        _stopPreview();
      }
    });

    _stateSub = _preview.playerStateStream.listen((state) {
      if (!mounted) return;
      if (state.processingState == ProcessingState.completed) {
        _stopPreview();
      }
    });
  }

  Future<void> _togglePreview() async {
    if (_isPlaying) {
      await _stopPreview();
      return;
    }
    try {
      setState(() {
        _isPlaying = true;
        _playheadSec = _startSec;
      });
      await _preview.playFrom(
        widget.sourceTrack.filePath,
        Duration(milliseconds: (_startSec * 1000).round()),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isPlaying = false;
        _playheadSec = null;
      });
      final s = AppStrings(widget.isHindi);
      showAppToast(
        context,
        s.hi ? 'ऑडियो प्रीव्यू नहीं चल सका।' : 'Could not preview audio file.',
        isError: true,
      );
    }
  }

  Future<void> _stopPreview() async {
    await _preview.pause();
    if (!mounted) return;
    setState(() {
      _isPlaying = false;
      _playheadSec = null;
    });
  }

  void _nudgeStart(double delta) {
    final next = (_startSec + delta).clamp(0.0, max(0.0, _endSec - 0.5));
    setState(() => _startSec = double.parse(next.toStringAsFixed(1)));
  }

  void _nudgeEnd(double delta) {
    final next = (_endSec + delta).clamp(min(_totalSec, _startSec + 0.5), _totalSec);
    setState(() => _endSec = double.parse(next.toStringAsFixed(1)));
  }

  void _resetSelection() {
    setState(() {
      _startSec = double.parse((_totalSec * 0.2).toStringAsFixed(1));
      _endSec = double.parse((_totalSec * 0.72).toStringAsFixed(1));
      _zoom = 1.0;
    });
  }

  Future<void> _handleCut() async {
    final s = AppStrings(widget.isHindi);
    await _stopPreview();
    setState(() => _trimming = true);
    try {
      final totalDuration = Duration(milliseconds: widget.sourceTrack.durationMs);
      final start = Duration(milliseconds: (_startSec * 1000).round());
      final end = Duration(milliseconds: (_endSec * 1000).round());
      final outFile = await _processor.trimAudio(
        sourcePath: widget.sourceTrack.filePath,
        start: start,
        end: end,
        totalDuration: totalDuration,
        outputExtension: widget.sourceTrack.format.toLowerCase(),
        locationId: widget.saveLocationId,
      );
      widget.onClipSaved();

      if (!mounted) return;
      final selectedDurationSec = max(0.5, _endSec - _startSec);
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => CutResultScreen(
            isHindi: widget.isHindi,
            outputFile: outFile,
            durationSec: selectedDurationSec,
            format: widget.sourceTrack.format,
            onClipUpdated: widget.onClipSaved,
            onSetRingtone: (file) {
              widget.onSetRingtoneForFile(file);
              Navigator.popUntil(context, (route) => route.isFirst);
            },
            onReturnHome: () {
              Navigator.popUntil(context, (route) => route.isFirst);
            },
          ),
        ),
      );
    } on AudioProcessException catch (e) {
      if (!mounted) return;
      showAppToast(context, e.message, isError: true);
    } catch (_) {
      if (!mounted) return;
      showAppToast(
        context,
        s.hi ? 'ऑडियो काटने में त्रुटि आई।' : 'Failed to trim audio.',
        isError: true,
      );
    } finally {
      if (mounted) setState(() => _trimming = false);
    }
  }

  @override
  void dispose() {
    _posSub?.cancel();
    _stateSub?.cancel();
    _preview.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings(widget.isHindi);
    final palette = AppPalette.of(context);
    final selectedSec = max(0.0, _endSec - _startSec);

    return Scaffold(
      body: Column(
        children: [
          AppTopHeader(
            title: s.workspaceTitle,
            subtitle:
                '${widget.sourceTrack.title} · ${widget.sourceTrack.format}',
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
              children: [
                // Waveform Editor
                WaveformView(
                  bars: _waveformBars,
                  durationSec: _totalSec,
                  startSec: _startSec,
                  endSec: _endSec,
                  playheadSec: _playheadSec,
                  zoom: _zoom,
                  interactive: !_trimming,
                  onRangeChanged: (start, end) {
                    setState(() {
                      _startSec = start;
                      _endSec = end;
                    });
                  },
                ),
                const SizedBox(height: 8),
                Text(
                  s.waveformHint,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: palette.muted),
                ),
                const SizedBox(height: 14),

                // Zoom & Reset row
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _zoom > 1.0
                            ? () => setState(() => _zoom = max(1.0, _zoom - 0.5))
                            : null,
                        icon: const Icon(Icons.zoom_out_rounded, size: 18),
                        label: Text(s.zoomOut),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _zoom < 3.0
                            ? () => setState(() => _zoom = min(3.0, _zoom + 0.5))
                            : null,
                        icon: const Icon(Icons.zoom_in_rounded, size: 18),
                        label: Text(s.zoomIn),
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton(
                      onPressed: _resetSelection,
                      child: const Icon(Icons.restart_alt_rounded, size: 20),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Start & End Time fine-tune cards
                Row(
                  children: [
                    Expanded(
                      child: _TimeAdjustCard(
                        label: s.startTime,
                        value: formatPreciseSeconds(_startSec),
                        accent: palette.primary,
                        onMinus: () => _nudgeStart(-0.5),
                        onPlus: () => _nudgeStart(0.5),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _TimeAdjustCard(
                        label: s.endTime,
                        value: formatPreciseSeconds(_endSec),
                        accent: palette.secondary,
                        onMinus: () => _nudgeEnd(-0.5),
                        onPlus: () => _nudgeEnd(0.5),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Selected duration readout + Play button
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: palette.cardPurple,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Row(
                    children: [
                      Material(
                        color: _isPlaying ? palette.secondary : palette.primary,
                        borderRadius: BorderRadius.circular(18),
                        child: InkWell(
                          onTap: _togglePreview,
                          borderRadius: BorderRadius.circular(18),
                          child: SizedBox(
                            width: 52,
                            height: 52,
                            child: Icon(
                              _isPlaying
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                              color: Colors.white,
                              size: 30,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.selectedDuration,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: palette.muted,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              formatPreciseSeconds(selectedSec),
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: palette.ink,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        widget.sourceTrack.format,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: palette.primaryInk,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  s.originalSafeNote,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: palette.muted),
                ),
              ],
            ),
          ),

          // Sticky Cut Audio CTA
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: FilledButton.icon(
                onPressed: _trimming ? null : _handleCut,
                icon: _trimming
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.content_cut_rounded),
                label: Text(_trimming ? s.processingTrim : s.cutAudioAction),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TimeAdjustCard extends StatelessWidget {
  final String label;
  final String value;
  final Color accent;
  final VoidCallback onMinus;
  final VoidCallback onPlus;

  const _TimeAdjustCard({
    required this.label,
    required this.value,
    required this.accent,
    required this.onMinus,
    required this.onPlus,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: accent,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: palette.ink,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              IconButton.filledTonal(
                onPressed: onMinus,
                style: IconButton.styleFrom(
                  backgroundColor: palette.surfaceTint,
                  minimumSize: const Size(42, 42),
                ),
                icon: Icon(Icons.remove_rounded, color: palette.ink, size: 18),
              ),
              IconButton.filledTonal(
                onPressed: onPlus,
                style: IconButton.styleFrom(
                  backgroundColor: palette.surfaceTint,
                  minimumSize: const Size(42, 42),
                ),
                icon: Icon(Icons.add_rounded, color: palette.ink, size: 18),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
