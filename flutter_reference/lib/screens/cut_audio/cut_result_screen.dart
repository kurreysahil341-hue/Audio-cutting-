import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path/path.dart' as p;
import '../../i18n/app_strings.dart';
import '../../services/audio_preview_service.dart';
import '../../services/my_cuts_repository.dart';
import '../../theme/app_theme.dart';
import '../../utils/format_utils.dart';
import '../../widgets/app_top_header.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/waveform_view.dart';

class CutResultScreen extends StatefulWidget {
  final bool isHindi;
  final File outputFile;
  final double durationSec;
  final String format;
  final VoidCallback onClipUpdated;
  final ValueChanged<File> onSetRingtone;
  final VoidCallback onReturnHome;

  const CutResultScreen({
    super.key,
    required this.isHindi,
    required this.outputFile,
    required this.durationSec,
    required this.format,
    required this.onClipUpdated,
    required this.onSetRingtone,
    required this.onReturnHome,
  });

  @override
  State<CutResultScreen> createState() => _CutResultScreenState();
}

class _CutResultScreenState extends State<CutResultScreen> {
  final AudioPreviewService _preview = AudioPreviewService();
  final MyCutsRepository _repo = MyCutsRepository();
  StreamSubscription<Duration>? _posSub;
  StreamSubscription<PlayerState>? _stateSub;

  late File _currentFile;
  late String _clipName;
  late List<double> _bars;
  double _playheadSec = 0;
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    _currentFile = widget.outputFile;
    _clipName = p.basenameWithoutExtension(_currentFile.path);
    _bars = generateWaveformBars(_currentFile.path, count: 48);

    _posSub = _preview.positionStream.listen((pos) {
      if (!mounted || !_isPlaying) return;
      setState(() {
        _playheadSec = (pos.inMilliseconds / 1000.0).clamp(0.0, widget.durationSec);
      });
    });

    _stateSub = _preview.playerStateStream.listen((state) {
      if (!mounted) return;
      if (state.processingState == ProcessingState.completed) {
        setState(() {
          _isPlaying = false;
          _playheadSec = 0;
        });
      }
    });
  }

  Future<void> _togglePreview() async {
    try {
      if (_isPlaying) {
        await _preview.pause();
        if (!mounted) return;
        setState(() => _isPlaying = false);
      } else {
        setState(() => _isPlaying = true);
        await _preview.playFrom(_currentFile.path, Duration.zero);
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _isPlaying = false);
      showAppToast(
        context,
        widget.isHindi ? 'ऑडियो नहीं चल सका।' : 'Could not play clip.',
        isError: true,
      );
    }
  }

  Future<void> _renameClip() async {
    final s = AppStrings(widget.isHindi);
    final newName = await showAppNameDialog(
      context,
      title: s.renameTitle,
      initialValue: _clipName,
      saveLabel: s.saveBtn,
      cancelLabel: s.cancelBtn,
    );
    if (newName == null || !mounted) return;

    try {
      await _preview.stop();
      final stat = await _currentFile.stat();
      final renamed = await _repo.renameClip(
        SavedCutClip(
          filePath: _currentFile.path,
          name: _clipName,
          format: widget.format,
          sizeBytes: stat.size,
          modifiedAt: stat.modified,
        ),
        newName,
      );
      setState(() {
        _currentFile = File(renamed.filePath);
        _clipName = renamed.name;
        _isPlaying = false;
        _playheadSec = 0;
      });
      widget.onClipUpdated();
      if (mounted) showAppToast(context, s.renameSuccess);
    } catch (_) {
      if (mounted) {
        showAppToast(
          context,
          s.hi ? 'नाम बदलने में त्रुटि आई।' : 'Could not rename clip.',
          isError: true,
        );
      }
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

    return Scaffold(
      body: Column(
        children: [
          AppTopHeader(title: s.cutResultTitle, subtitle: s.savedToMyCuts),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: [
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [palette.cardPurple, palette.cardPink],
                    ),
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 62,
                        height: 62,
                        decoration: BoxDecoration(
                          color: palette.surface,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Icon(
                          Icons.check_circle_outline_rounded,
                          color: palette.primary,
                          size: 34,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        _clipName,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: palette.ink,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${widget.format} · ${formatPreciseSeconds(widget.durationSec)}',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: palette.primaryInk,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        s.cutResultSubtitle,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          color: palette.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                WaveformView(
                  bars: _bars,
                  durationSec: widget.durationSec,
                  startSec: 0,
                  endSec: widget.durationSec,
                  playheadSec: _isPlaying || _playheadSec > 0 ? _playheadSec : null,
                  interactive: false,
                  height: 112,
                ),
                const SizedBox(height: 8),
                Text(
                  '${formatPreciseSeconds(_playheadSec)} / ${formatPreciseSeconds(widget.durationSec)}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: palette.muted,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: _togglePreview,
                  icon: Icon(
                    _isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  ),
                  label: Text(_isPlaying ? s.pause : s.previewCutAudio),
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: palette.secondary,
                  ),
                  onPressed: () => widget.onSetRingtone(_currentFile),
                  icon: const Icon(Icons.notifications_active_rounded),
                  label: Text(s.setAsRingtoneBtn),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _renameClip,
                        icon: const Icon(Icons.edit_rounded, size: 18),
                        label: Text(s.saveSeparately),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.content_cut_rounded, size: 18),
                        label: Text(s.cutMore),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextButton.icon(
                  onPressed: widget.onReturnHome,
                  icon: const Icon(Icons.home_rounded),
                  label: Text(s.returnHome),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
