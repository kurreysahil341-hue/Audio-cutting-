import 'package:on_audio_query/on_audio_query.dart';

class DeviceAudioTrack {
  final int id;
  final String title;
  final String filePath;
  final String format; // MP3, WAV, M4A
  final int durationMs;
  final int sizeBytes;

  const DeviceAudioTrack({
    required this.id,
    required this.title,
    required this.filePath,
    required this.format,
    required this.durationMs,
    required this.sizeBytes,
  });

  String get formattedDuration {
    final totalSeconds = (durationMs / 1000).round();
    final mins = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final secs = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }
}

class DeviceAudioService {
  final OnAudioQuery _audioQuery = OnAudioQuery();
  static const Set<String> _supportedExtensions = {'mp3', 'wav', 'm4a'};

  /// Queries real MP3, WAV, and M4A files from device storage (read-only).
  /// Never modifies or deletes any original audio file.
  Future<List<DeviceAudioTrack>> loadSupportedAudioFiles() async {
    try {
      final songs = await _audioQuery.querySongs(
        sortType: SongSortType.DATE_ADDED,
        orderType: OrderType.DESC_OR_GREATER,
        uriType: UriType.EXTERNAL,
        ignoreCase: true,
      );

      final results = <DeviceAudioTrack>[];
      for (final song in songs) {
        final ext = song.fileExtension.toLowerCase();
        final duration = song.duration ?? 0;
        if (!_supportedExtensions.contains(ext) || duration <= 0) {
          continue;
        }

        results.add(
          DeviceAudioTrack(
            id: song.id,
            title: song.title.isNotEmpty ? song.title : song.displayNameWOExt,
            filePath: song.data,
            format: ext.toUpperCase(),
            durationMs: duration,
            sizeBytes: song.size,
          ),
        );
      }

      return results;
    } catch (_) {
      return [];
    }
  }
}
