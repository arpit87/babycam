import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

class Lullaby {
  final String id;
  final String title;
  final String subtitle;
  final String asset; // path under assets/
  final String emoji;
  const Lullaby(this.id, this.title, this.subtitle, this.asset, this.emoji);
}

const List<Lullaby> kLullabies = [
  Lullaby('lullaby', 'Twinkle Lullaby', 'Classic melody', 'lullabies/lullaby.wav', '🌙'),
  Lullaby('white_noise', 'White Noise', 'Static hush', 'lullabies/white_noise.wav', '🌫️'),
  Lullaby('brown_noise', 'Brown Noise', 'Deep rumble', 'lullabies/brown_noise.wav', '🟫'),
  Lullaby('rain', 'Rainfall', 'Gentle rain', 'lullabies/rain.wav', '🌧️'),
  Lullaby('ocean', 'Ocean Waves', 'Rolling surf', 'lullabies/ocean.wav', '🌊'),
  Lullaby('heartbeat', 'Heartbeat', 'Womb-like pulse', 'lullabies/heartbeat.wav', '❤️'),
];

class LullabyService extends ChangeNotifier {
  LullabyService._();
  static final LullabyService instance = LullabyService._();

  final AudioPlayer _player = AudioPlayer();
  Lullaby? _current;
  double _volume = 0.7;
  bool _playing = false;

  Lullaby? get current => _current;
  bool get isPlaying => _playing;
  double get volume => _volume;

  Future<void> play(Lullaby l) async {
    _current = l;
    await _player.setReleaseMode(ReleaseMode.loop);
    await _player.setVolume(_volume);
    await _player.play(AssetSource(l.asset));
    _playing = true;
    notifyListeners();
  }

  Future<void> stop() async {
    await _player.stop();
    _playing = false;
    _current = null;
    notifyListeners();
  }

  Future<void> setVolume(double v) async {
    _volume = v.clamp(0.0, 1.0);
    await _player.setVolume(_volume);
    notifyListeners();
  }
}
