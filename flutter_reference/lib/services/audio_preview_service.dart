import 'package:just_audio/just_audio.dart';

class AudioPreviewService {
  final AudioPlayer _player = AudioPlayer();
  String? _currentPath;

  String? get currentPath => _currentPath;
  bool get isPlaying => _player.playing;
  Stream<PlayerState> get playerStateStream => _player.playerStateStream;
  Stream<Duration> get positionStream => _player.positionStream;
  Stream<Duration?> get durationStream => _player.durationStream;

  Future<void> togglePreview(String filePath) async {
    if (_currentPath == filePath && _player.playing) {
      await _player.pause();
      return;
    }

    if (_currentPath != filePath) {
      _currentPath = filePath;
      await _player.setFilePath(filePath);
    }

    await _player.play();
  }

  Future<void> playFrom(String filePath, Duration position) async {
    if (_currentPath != filePath) {
      _currentPath = filePath;
      await _player.setFilePath(filePath);
    }
    await _player.seek(position);
    await _player.play();
  }

  Future<void> pause() async {
    await _player.pause();
  }

  Future<void> seek(Duration position) async {
    await _player.seek(position);
  }

  Future<Duration?> loadDuration(String filePath) async {
    final probe = AudioPlayer();
    try {
      return await probe.setFilePath(filePath);
    } catch (_) {
      return null;
    } finally {
      await probe.dispose();
    }
  }

  Future<void> stop() async {
    try {
      await _player.stop();
    } catch (_) {
      // ignore player stop errors on uninitialized source
    }
    _currentPath = null;
  }

  Future<void> dispose() async {
    await _player.dispose();
  }
}
