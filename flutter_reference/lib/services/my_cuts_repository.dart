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

  Future<List<SavedCutClip>> loadSavedClips() async {
    final dir = await _storagePathService.getMyCutsDirectory();
    final entities = await dir.list().toList();

    final clips = <SavedCutClip>[];
    for (final entity in entities) {
      if (entity is! File) continue;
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

    clips.sort((a, b) => b.modifiedAt.compareTo(a.modifiedAt));
    return clips;
  }

  Future<SavedCutClip> renameClip(SavedCutClip clip, String newBaseName) async {
    final clean = newBaseName.trim().replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
    final ext = p.extension(clip.filePath);
    final dir = p.dirname(clip.filePath);
    final newPath = p.join(dir, '$clean$ext');
    final renamed = await File(clip.filePath).rename(newPath);
    final stat = await renamed.stat();

    return SavedCutClip(
      filePath: renamed.path,
      name: clean,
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
