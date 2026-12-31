import 'package:flutter/material.dart';
import '../../services/audio_preview_service.dart';
import '../../services/device_audio_service.dart';

class SelectAudioScreen extends StatefulWidget {
  final bool isHindi;
  const SelectAudioScreen({super.key, required this.isHindi});

  @override
  State<SelectAudioScreen> createState() => _SelectAudioScreenState();
}

class _SelectAudioScreenState extends State<SelectAudioScreen> {
  final DeviceAudioService _audioService = DeviceAudioService();
  final AudioPreviewService _previewService = AudioPreviewService();
  final TextEditingController _searchController = TextEditingController();

  List<DeviceAudioTrack> _tracks = [];
  bool _loading = true;
  String? _playingPath;

  @override
  void initState() {
    super.initState();
    _loadAudio();
  }

  Future<void> _loadAudio() async {
    setState(() => _loading = true);
    final items = await _audioService.loadSupportedAudioFiles();
    if (!mounted) return;
    setState(() {
      _tracks = items;
      _loading = false;
    });
  }

  Future<void> _togglePlay(DeviceAudioTrack track) async {
    final wasPlayingSame = _playingPath == track.filePath;
    await _previewService.togglePreview(track.filePath);
    if (!mounted) return;
    setState(() {
      _playingPath = wasPlayingSame ? null : track.filePath;
    });
  }

  @override
  void dispose() {
    _previewService.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hi = widget.isHindi;
    final query = _searchController.text.trim().toLowerCase();
    final filtered = _tracks.where((t) {
      return query.isEmpty ||
          t.title.toLowerCase().contains(query) ||
          t.format.toLowerCase().contains(query);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'ऐप निर्माता: साहिल कुर्रे',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
            ),
            Text(hi ? 'ऑडियो चुनें' : 'Select Audio'),
          ],
        ),
        actions: [
          IconButton(
            onPressed: _loadAudio,
            icon: const Icon(Icons.refresh_rounded),
            tooltip: hi ? 'ताज़ा करें' : 'Refresh',
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: hi ? 'ऑडियो का नाम खोजें...' : 'Search audio filename...',
                prefixIcon: const Icon(Icons.search_rounded),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : filtered.isEmpty
                    ? Center(
                        child: Text(
                          hi
                              ? 'कोई MP3, WAV या M4A ऑडियो फ़ाइल नहीं मिली'
                              : 'No MP3, WAV, or M4A audio files found',
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final track = filtered[index];
                          final isPlaying = _playingPath == track.filePath;
                          return Card(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: ListTile(
                              leading: IconButton.filledTonal(
                                onPressed: () => _togglePlay(track),
                                icon: Icon(
                                  isPlaying
                                      ? Icons.pause_rounded
                                      : Icons.play_arrow_rounded,
                                ),
                              ),
                              title: Text(
                                track.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              subtitle: Text(
                                '${track.format} · ${track.formattedDuration}',
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
