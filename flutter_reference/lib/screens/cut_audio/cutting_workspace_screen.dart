import 'package:flutter/material.dart';
import '../../services/audio_processing_service.dart';
import '../../services/device_audio_service.dart';

class CuttingWorkspaceScreen extends StatefulWidget {
  final bool isHindi;
  final DeviceAudioTrack sourceTrack;

  const CuttingWorkspaceScreen({
    super.key,
    required this.isHindi,
    required this.sourceTrack,
  });

  @override
  State<CuttingWorkspaceScreen> createState() => _CuttingWorkspaceScreenState();
}

class _CuttingWorkspaceScreenState extends State<CuttingWorkspaceScreen> {
  final AudioProcessingService _processor = AudioProcessingService();
  late double _startSec;
  late double _endSec;
  bool _trimming = false;

  @override
  void initState() {
    super.initState();
    final total = widget.sourceTrack.durationMs / 1000.0;
    _startSec = total * 0.2;
    _endSec = total * 0.72;
  }

  Future<void> _handleTrim() async {
    final hi = widget.isHindi;
    final totalDuration = Duration(milliseconds: widget.sourceTrack.durationMs);
    final start = Duration(milliseconds: (_startSec * 1000).round());
    final end = Duration(milliseconds: (_endSec * 1000).round());

    setState(() => _trimming = true);
    try {
      final outFile = await _processor.trimAudio(
        sourcePath: widget.sourceTrack.filePath,
        start: start,
        end: end,
        totalDuration: totalDuration,
        outputExtension: widget.sourceTrack.format.toLowerCase(),
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            hi
                ? 'क्लिप सहेजी गई: ${outFile.uri.pathSegments.last}'
                : 'Clip saved: ${outFile.uri.pathSegments.last}',
          ),
        ),
      );
    } on AudioProcessException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } finally {
      if (mounted) setState(() => _trimming = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hi = widget.isHindi;
    final totalSec =
        (widget.sourceTrack.durationMs / 1000.0).clamp(1.0, double.infinity);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'ऐप निर्माता: साहिल कुर्रे',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
            ),
            Text(hi ? 'ऑडियो कटिंग' : 'Cut Workspace'),
          ],
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.sourceTrack.title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            RangeSlider(
              values: RangeValues(_startSec, _endSec),
              min: 0,
              max: totalSec,
              onChanged: (values) {
                if (values.end - values.start >= 0.5) {
                  setState(() {
                    _startSec = values.start;
                    _endSec = values.end;
                  });
                }
              },
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('${hi ? 'शुरू' : 'Start'}: ${_startSec.toStringAsFixed(1)}s'),
                Text('${hi ? 'अंत' : 'End'}: ${_endSec.toStringAsFixed(1)}s'),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              hi
                  ? 'मूल ऑडियो फ़ाइल सुरक्षित रहती है (Music/AudioCutter/MyCuts में नई फ़ाइल बनेगी)'
                  : 'Original file stays untouched (saves a new clip to Music/AudioCutter/MyCuts)',
              style: const TextStyle(fontSize: 12),
            ),
            const Spacer(),
            FilledButton.icon(
              onPressed: _trimming ? null : _handleTrim,
              icon: const Icon(Icons.content_cut_rounded),
              label: Text(
                _trimming
                    ? (hi ? 'काटा जा रहा है...' : 'Trimming...')
                    : (hi ? 'ऑडियो काटें' : 'Cut Audio'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
