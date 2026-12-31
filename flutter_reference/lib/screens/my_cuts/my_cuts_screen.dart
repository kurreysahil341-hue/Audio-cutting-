import 'package:flutter/material.dart';
import '../../services/audio_preview_service.dart';
import '../../services/my_cuts_repository.dart';

class MyCutsScreen extends StatefulWidget {
  final bool isHindi;
  final ValueChanged<List<SavedCutClip>> onSendToJoin;

  const MyCutsScreen({
    super.key,
    required this.isHindi,
    required this.onSendToJoin,
  });

  @override
  State<MyCutsScreen> createState() => _MyCutsScreenState();
}

class _MyCutsScreenState extends State<MyCutsScreen> {
  final MyCutsRepository _repo = MyCutsRepository();
  final AudioPreviewService _preview = AudioPreviewService();

  List<SavedCutClip> _clips = [];
  final Set<String> _selectedPaths = {};
  String? _playingPath;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    setState(() => _loading = true);
    final list = await _repo.loadSavedClips();
    if (!mounted) return;
    setState(() {
      _clips = list;
      _loading = false;
    });
  }

  Future<void> _togglePlay(SavedCutClip clip) async {
    final same = _playingPath == clip.filePath;
    await _preview.togglePreview(clip.filePath);
    if (!mounted) return;
    setState(() => _playingPath = same ? null : clip.filePath);
  }

  Future<void> _confirmDelete(SavedCutClip clip) async {
    final hi = widget.isHindi;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(hi ? 'क्लिप हटाएं?' : 'Delete clip?'),
        content: Text(clip.name),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(hi ? 'रद्द करें' : 'Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(hi ? 'हटाएं' : 'Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await _repo.deleteClip(clip);
      _selectedPaths.remove(clip.filePath);
      await _refresh();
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
    final allSelected =
        _clips.isNotEmpty && _selectedPaths.length == _clips.length;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'ऐप निर्माता: साहिल कुर्रे',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
            ),
            Text(hi ? 'मेरे कट्स' : 'My Cuts'),
          ],
        ),
        actions: [
          if (_clips.isNotEmpty)
            TextButton(
              onPressed: () {
                setState(() {
                  if (allSelected) {
                    _selectedPaths.clear();
                  } else {
                    _selectedPaths.addAll(_clips.map((c) => c.filePath));
                  }
                });
              },
              child: Text(
                allSelected
                    ? (hi ? 'चयन हटाएं' : 'Clear')
                    : (hi ? 'सभी चुनें' : 'Select All'),
              ),
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _clips.isEmpty
              ? Center(
                  child: Text(
                    hi ? 'अभी कोई सहेजी गई क्लिप नहीं है' : 'No saved cuts yet',
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: _clips.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final clip = _clips[index];
                    final selected = _selectedPaths.contains(clip.filePath);
                    final playing = _playingPath == clip.filePath;
                    return Card(
                      child: ListTile(
                        leading: Checkbox(
                          value: selected,
                          onChanged: (_) {
                            setState(() {
                              if (selected) {
                                _selectedPaths.remove(clip.filePath);
                              } else {
                                _selectedPaths.add(clip.filePath);
                              }
                            });
                          },
                        ),
                        title: Text(clip.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                        subtitle: Text(clip.format),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              onPressed: () => _togglePlay(clip),
                              icon: Icon(
                                playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                              ),
                            ),
                            IconButton(
                              onPressed: () => _confirmDelete(clip),
                              icon: const Icon(Icons.delete_outline_rounded),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
      bottomNavigationBar: _selectedPaths.length >= 2
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: FilledButton.icon(
                  onPressed: () {
                    final selectedClips = _clips
                        .where((c) => _selectedPaths.contains(c.filePath))
                        .toList();
                    widget.onSendToJoin(selectedClips);
                  },
                  icon: const Icon(Icons.layers_rounded),
                  label: Text(
                    hi
                        ? 'चुनी क्लिप्स जोड़ें (${_selectedPaths.length})'
                        : 'Join Selected (${_selectedPaths.length})',
                  ),
                ),
              ),
            )
          : null,
    );
  }
}
