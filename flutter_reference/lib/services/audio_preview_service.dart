import 'package:just_audio/just_audio.dart';

class AudioPreviewService {
  final AudioPlayer _player = AudioPlayer();
  String? _currentPath;

  String? get currentPath => _currentPath;
  Stream<PlayerState> get playerStateStream => _player.playerStateStream;
  Stream<Duration> get positionStream => _player.positionStream;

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

  Future<void> stop() async {
    await _player.stop();
    _currentPath = null;
  }

  Future<void> dispose() async {
    await _player.dispose();
  }
}
