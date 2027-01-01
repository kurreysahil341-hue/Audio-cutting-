import 'dart:async';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import '../../i18n/app_strings.dart';
import '../../services/audio_preview_service.dart';
import '../../services/audio_processing_service.dart';
import '../../services/my_cuts_repository.dart';
import '../../theme/app_theme.dart';
import '../../utils/format_utils.dart';
import '../../widgets/app_top_header.dart';
import '../../widgets/dialogs.dart';

class JoinPreviewScreen extends StatefulWidget {
  final bool isHindi;
  final List<SavedCutClip> clips;
  final String saveLocationId;
  final VoidCallback onMergedSaved;

  const JoinPreviewScreen({
    super.key,
    required this.isHindi,
    required this.clips,
    required this.saveLocationId,
    required this.onMergedSaved,
  });

  @override
  State<JoinPreviewScreen> createState() => _JoinPreviewScreenState();
}

class _JoinPreviewScreenState extends State<JoinPreviewScreen> {
  final AudioPreviewService _preview = AudioPreviewService();
  final AudioProcessingService _processor = AudioProcessingService();
  final TextEditingController _nameController =
      TextEditingController(text: 'Joined_Ringtone_Mix');
  StreamSubscription<PlayerState>? _stateSub;
  StreamSubscription<Duration>? _posSub;

  List<double> _clipDurations = [];
  int _currentIndex = -1;
  double _currentOffsetSec = 0;
  bool _isPlaying = false;
  bool _merging = false;

  @override
  void initState() {
    super.initState();
    _clipDurations = List<double>.filled(widget.clips.length, 5.0);
    _probeDurations();

    _posSub = _preview.positionStream.listen((pos) {
      if (!mounted || !_isPlaying) return;
      setState(() => _currentOffsetSec = pos.inMilliseconds / 1000.0);
    });

    _stateSub = _preview.playerStateStream.listen((state) {
      if (!mounted || !_isPlaying) return;
      if (state.processingState == ProcessingState.completed) {
        _playNext();
      }
    });
  }

  Future<void> _probeDurations() async {
    final probed = <double>[];
    for (final clip in widget.clips) {
      final d = await _preview.loadDuration(clip.filePath);
      final sec = (d?.inMilliseconds ?? 5000) / 1000.0;
      probed.add(sec > 0.2 ? sec : 1.0);
    }
    if (!mounted) return;
    setState(() => _clipDurations = probed);
  }

  double get _totalDurationSec {
    final sum = _clipDurations.fold<double>(0, (acc, v) => acc + v);
    return sum > 0 ? sum : 1.0;
  }

  double get _overallProgress {
    if (_currentIndex < 0) return 0.0;
    double elapsed = _currentOffsetSec;
    for (var i = 0; i < _currentIndex && i < _clipDurations.length; i++) {
      elapsed += _clipDurations[i];
    }
    return (elapsed / _totalDurationSec).clamp(0.0, 1.0);
  }

  Future<void> _playAtIndex(int index) async {
    if (index < 0 || index >= widget.clips.length) {
      await _stopSequence();
      return;
    }
    try {
      setState(() {
        _currentIndex = index;
        _currentOffsetSec = 0;
        _isPlaying = true;
      });
      await _preview.playFrom(widget.clips[index].filePath, Duration.zero);
    } catch (_) {
      await _stopSequence();
    }
  }

  Future<void> _playNext() async {
    final next = _currentIndex + 1;
    if (next < widget.clips.length) {
      await _playAtIndex(next);
    } else {
      await _stopSequence();
    }
  }

  Future<void> _stopSequence() async {
    await _preview.stop();
    if (!mounted) return;
    setState(() {
      _isPlaying = false;
      _currentIndex = -1;
      _currentOffsetSec = 0;
    });
  }

  Future<void> _mergeAndSave() async {
    final s = AppStrings(widget.isHindi);
    await _stopSequence();
    setState(() => _merging = true);
    try {
      await _processor.joinClips(
        clipPaths: widget.clips.map((c) => c.filePath).toList(),
        customBaseName: _nameController.text.trim(),
        locationId: widget.saveLocationId,
      );
      widget.onMergedSaved();
      if (!mounted) return;
      showAppToast(context, s.joinSuccess);
      Navigator.pop(context);
    } on AudioProcessException catch (e) {
      if (!mounted) return;
      showAppToast(context, e.message, isError: true);
    } finally {
      if (mounted) setState(() => _merging = false);
    }
  }

  @override
  void dispose() {
    _posSub?.cancel();
    _stateSub?.cancel();
    _preview.dispose();
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings(widget.isHindi);
    final palette = AppPalette.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final total = _totalDurationSec;
    final elapsedSec = total * _overallProgress;

    return Scaffold(
      body: Column(
        children: [
          AppTopHeader(
            title: s.joinPreviewTitle,
            subtitle: s.joinPreviewSubtitle,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
              children: [
                // Sequential segmented timeline bar matching preview
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: palette.surface,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            formatPreciseSeconds(elapsedSec),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: palette.muted,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                          Text(
                            formatPreciseSeconds(total),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: palette.muted,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      LayoutBuilder(
                        builder: (ctx, constraints) {
                          final w = constraints.maxWidth;
                          return SizedBox(
                            height: 54,
                            child: Stack(
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                    color: palette.surfaceTint,
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  padding: const EdgeInsets.all(4),
                                  child: Row(
                                    children: List.generate(widget.clips.length, (i) {
                                      final flex = (_clipDurations[i] * 100)
                                          .round()
                                          .clamp(10, 10000);
                                      final isPink = i.isOdd;
                                      final active = _currentIndex == i;
                                      return Expanded(
                                        flex: flex,
                                        child: Container(
                                          margin: const EdgeInsets.symmetric(
                                            horizontal: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: active
                                                ? (isPink
                                                    ? palette.secondary
                                                    : palette.primary)
                                                : (isPink
                                                    ? palette.iconBgPink
                                                    : palette.iconBgPurple),
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                          child: Center(
                                            child: Text(
                                              (i + 1)
                                                  .toString()
                                                  .padLeft(2, '0'),
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w800,
                                                color: active
                                                    ? Colors.white
                                                    : (isPink
                                                        ? palette.secondaryInk
                                                        : palette.primaryInk),
                                              ),
                                            ),
                                          ),
                                        ),
                                      );
                                    }),
                                  ),
                                ),
                                if (_currentIndex >= 0)
                                  Positioned(
                                    left: (_overallProgress * w).clamp(0.0, w - 3),
                                    top: 0,
                                    bottom: 0,
                                    child: Container(
                                      width: 2.5,
                                      color: isDark ? Colors.white : palette.ink,
                                    ),
                                  ),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                TextField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: s.joinedNameTitle,
                    filled: true,
                    fillColor: palette.surface,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                for (var i = 0; i < widget.clips.length; i++) ...[
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: _currentIndex == i
                          ? palette.cardPurple
                          : palette.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: _currentIndex == i
                          ? Border.all(color: palette.primary, width: 1.5)
                          : null,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: _currentIndex == i
                                ? palette.primary
                                : palette.iconBgPurple,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: Text(
                              (i + 1).toString().padLeft(2, '0'),
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                color: _currentIndex == i
                                    ? Colors.white
                                    : palette.primaryInk,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.clips[i].name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: palette.ink,
                                ),
                              ),
                              Text(
                                _currentIndex == i
                                    ? s.currentlyPlaying
                                    : '${widget.clips[i].format} · ${formatDuration(Duration(milliseconds: (_clipDurations[i] * 1000).round()))} · ${formatBytes(widget.clips[i].sizeBytes)}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: _currentIndex == i
                                      ? palette.primaryInk
                                      : palette.muted,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => _playAtIndex(i),
                          icon: Icon(
                            _currentIndex == i && _isPlaying
                                ? Icons.graphic_eq_rounded
                                : Icons.play_arrow_rounded,
                            color: palette.primaryInk,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  OutlinedButton.icon(
                    onPressed: _isPlaying ? _stopSequence : () => _playAtIndex(0),
                    icon: Icon(
                      _isPlaying ? Icons.stop_rounded : Icons.play_arrow_rounded,
                    ),
                    label: Text(
                      _isPlaying ? s.pause : s.previewCombinedBtn,
                    ),
                  ),
                  const SizedBox(height: 10),
                  FilledButton.icon(
                    onPressed: _merging ? null : _mergeAndSave,
                    icon: const Icon(Icons.save_rounded),
                    label: Text(_merging ? s.processingJoin : s.joinAndSaveBtn),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
