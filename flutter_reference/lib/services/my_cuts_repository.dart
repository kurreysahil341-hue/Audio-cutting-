import 'dart:io';
import 'package:path/path.dart' as p;
import 'storage_path_service.dart';

class SavedCutClip {
  final String filePath;
  final String name;
  final String format;
  final int sizeBytes;
  final DateTime modifiedAt;

  const SavedCutClip({
    required this.filePath,
    required this.name,
    required this.format,
    required this.sizeBytes,
    required this.modifiedAt,
  });
}

class MyCutsRepository {
  final StoragePathService _storagePathService = StoragePathService();
  static const Set<String> _audioExts = {'.mp3', '.wav', '.m4a'};

  Future<List<SavedCutClip>> loadSavedClips({String locationId = 'music'}) async {
    final clips = <SavedCutClip>[];
    final seenPaths = <String>{};

    // Load from active selected folder plus default Music/AudioCutter/MyCuts so no saved clip is hidden
    final folders = <String>{locationId, 'music'};
    for (final folderId in folders) {
      try {
        final dir = await _storagePathService.getMyCutsDirectory(
          locationId: folderId,
        );
        if (!await dir.exists()) continue;
        final entities = await dir.list().toList();

        for (final entity in entities) {
          if (entity is! File) continue;
          final normalized = p.normalize(entity.path);
          if (!seenPaths.add(normalized)) continue;
          final ext = p.extension(entity.path).toLowerCase();
          if (!_audioExts.contains(ext)) continue;
          final stat = await entity.stat();
          clips.add(
            SavedCutClip(
              filePath: entity.path,
              name: p.basenameWithoutExtension(entity.path),
              format: ext.replaceFirst('.', '').toUpperCase(),
              sizeBytes: stat.size,
              modifiedAt: stat.modified,
            ),
          );
        }
      } catch (_) {
        // Skip unreadable directory safely
      }
    }

    clips.sort((a, b) => b.modifiedAt.compareTo(a.modifiedAt));
    return clips;
  }

  Future<SavedCutClip> renameClip(SavedCutClip clip, String newBaseName) async {
    final clean = newBaseName.trim().replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
    if (clean.isEmpty) {
      throw const FileSystemException('File name cannot be empty.');
    }
    final ext = p.extension(clip.filePath);
    final dir = p.dirname(clip.filePath);
    var candidatePath = p.join(dir, '$clean$ext');
    var finalBase = clean;
    var suffix = 2;
    while (p.normalize(candidatePath) != p.normalize(clip.filePath) &&
        await File(candidatePath).exists()) {
      finalBase = '${clean}_$suffix';
      candidatePath = p.join(dir, '$finalBase$ext');
      suffix += 1;
    }

    final renamed = await File(clip.filePath).rename(candidatePath);
    final stat = await renamed.stat();

    return SavedCutClip(
      filePath: renamed.path,
      name: finalBase,
      format: clip.format,
      sizeBytes: stat.size,
      modifiedAt: stat.modified,
    );
  }

  Future<void> deleteClip(SavedCutClip clip) async {
    final file = File(clip.filePath);
    if (await file.exists()) {
      await file.delete();
    }
  }
}
