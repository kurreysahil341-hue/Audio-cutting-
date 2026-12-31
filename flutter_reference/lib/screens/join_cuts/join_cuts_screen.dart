import 'package:flutter/material.dart';
import '../../services/audio_preview_service.dart';
import '../../services/audio_processing_service.dart';
import '../../services/my_cuts_repository.dart';

class JoinCutsScreen extends StatefulWidget {
  final bool isHindi;
  final List<SavedCutClip> initialClips;

  const JoinCutsScreen({
    super.key,
    required this.isHindi,
    required this.initialClips,
  });

  @override
  State<JoinCutsScreen> createState() => _JoinCutsScreenState();
}

class _JoinCutsScreenState extends State<JoinCutsScreen> {
  final AudioProcessingService _processor = AudioProcessingService();
  final AudioPreviewService _preview = AudioPreviewService();
  late List<SavedCutClip> _orderedClips;
  String? _playingPath;
  bool _merging = false;

  @override
  void initState() {
    super.initState();
    _orderedClips = List<SavedCutClip>.from(widget.initialClips);
  }

  Future<void> _mergeAndSave() async {
    final hi = widget.isHindi;
    if (_orderedClips.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            hi
                ? 'जोड़ने के लिए कम से कम 2 क्लिप्स चुनें'
                : 'Select at least 2 clips to join',
          ),
        ),
      );
      return;
    }

    setState(() => _merging = true);
    try {
      final mergedFile = await _processor.joinClips(
        clipPaths: _orderedClips.map((c) => c.filePath).toList(),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            hi
                ? 'संयुक्त ऑडियो सहेजा गया: ${mergedFile.uri.pathSegments.last}'
                : 'Merged audio saved: ${mergedFile.uri.pathSegments.last}',
          ),
        ),
      );
    } on AudioProcessException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } finally {
      if (mounted) setState(() => _merging = false);
    }
  }

  @override
  void dispose() {
    _preview.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hi = widget.isHindi;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'ऐप निर्माता: साहिल कुर्रे',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
            ),
            Text(hi ? 'क्लिप्स जोड़ें' : 'Join Cuts'),
          ],
        ),
      ),
      body: ReorderableListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _orderedClips.length,
        onReorder: (oldIndex, newIndex) {
          setState(() {
            if (newIndex > oldIndex) newIndex -= 1;
            final moved = _orderedClips.removeAt(oldIndex);
            _orderedClips.insert(newIndex, moved);
          });
        },
        itemBuilder: (context, index) {
          final clip = _orderedClips[index];
          final playing = _playingPath == clip.filePath;
          return Card(
            key: ValueKey(clip.filePath),
            child: ListTile(
              leading: Text(
                (index + 1).toString().padLeft(2, '0'),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              title: Text(clip.name, maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: Text(clip.format),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    onPressed: () async {
                      final same = _playingPath == clip.filePath;
                      await _preview.togglePreview(clip.filePath);
                      if (!mounted) return;
                      setState(() => _playingPath = same ? null : clip.filePath);
                    },
                    icon: Icon(
                      playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      setState(() => _orderedClips.removeAt(index));
                    },
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
          );
        },
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton.icon(
            onPressed: _merging ? null : _mergeAndSave,
            icon: const Icon(Icons.save_rounded),
            label: Text(
              _merging
                  ? (hi ? 'क्लिप्स जोड़ी जा रही हैं...' : 'Merging clips...')
                  : (hi ? 'जोड़ें और सहेजें' : 'Join & Save'),
            ),
          ),
        ),
      ),
    );
  }
}
