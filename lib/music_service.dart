import 'package:audioplayers/audioplayers.dart';

class MusicService {
  static final MusicService _instance = MusicService._internal();
  factory MusicService() => _instance;
  MusicService._internal();

  AudioPlayer? _musicPlayer;
  bool _isMusicEnabled = true;

  Future<void> initialize() async {
    try {
      _musicPlayer = AudioPlayer();
      await _musicPlayer!.setReleaseMode(ReleaseMode.loop);
      await _musicPlayer!.setVolume(0.3);
      print('✅ MusicService initialized');
    } catch (e) {
      print('❌ Error initializing music: $e');
      _musicPlayer = null;
    }
  }

  Future<void> playBackgroundMusic() async {
    if (_musicPlayer == null || !_isMusicEnabled) return;
    
    try {
      await _musicPlayer!.play(AssetSource('audio/game_music.mp3'));
      print('🎵 Background music started');
    } catch (e) {
      print('❌ Error playing background music: $e');
      print('⚠️ Asegúrate de colocar el archivo game_music.mp3 en assets/audio/');
    }
  }

  Future<void> stopMusic() async {
    if (_musicPlayer == null) return;
    
    try {
      await _musicPlayer!.stop();
      print('⏹️ Music stopped');
    } catch (e) {
      print('❌ Error stopping music: $e');
    }
  }

  Future<void> pauseMusic() async {
    if (_musicPlayer == null) return;
    
    try {
      await _musicPlayer!.pause();
    } catch (e) {
      print('❌ Error pausing music: $e');
    }
  }

  Future<void> resumeMusic() async {
    if (_musicPlayer == null || !_isMusicEnabled) return;
    
    try {
      await _musicPlayer!.resume();
    } catch (e) {
      print('❌ Error resuming music: $e');
    }
  }

  void toggleMusic() {
    _isMusicEnabled = !_isMusicEnabled;
    if (_isMusicEnabled) {
      resumeMusic();
    } else {
      pauseMusic();
    }
  }

  bool get isMusicEnabled => _isMusicEnabled;

  Future<void> dispose() async {
    if (_musicPlayer != null) {
      await _musicPlayer!.stop();
      await _musicPlayer!.dispose();
      _musicPlayer = null;
      print('🗑️ MusicService disposed');
    }
  }
}
