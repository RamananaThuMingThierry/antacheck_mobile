import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AppSoundPlayer {
  const AppSoundPlayer._();

  static const _storage = FlutterSecureStorage();
  static const _soundEnabledKey = 'app_sound_enabled';
  static const _soundVolumeKey = 'app_sound_volume';

  static Future<void> play(AudioPlayer player, String assetPath) async {
    final enabled = await _storage.read(key: _soundEnabledKey);

    if (enabled == 'false') {
      return;
    }

    final volume = _volumeFromStorage(await _storage.read(key: _soundVolumeKey));

    await player.stop();
    await player.setVolume(volume);
    await player.play(AssetSource(assetPath));
  }

  static double _volumeFromStorage(String? value) {
    final parsed = double.tryParse(value ?? '');

    if (parsed == null) {
      return 0.80;
    }

    return parsed.clamp(0.0, 1.0).toDouble();
  }
}
