import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'package:game_core/game_core.dart';

final class FlutterAudioDriver implements AudioDriver {
  AudioPlayer? _music;
  AudioPlayer? _effects;

  @override
  Future<void> startMusic(String asset) async {
    final player = _music ??= AudioPlayer();
    await player.setReleaseMode(ReleaseMode.loop);
    await player.play(AssetSource(asset));
  }

  @override
  Future<void> stopMusic() async {
    await _music?.stop();
  }

  @override
  Future<void> playEffect(String asset) async {
    final player = _effects ??= AudioPlayer();
    await player.setReleaseMode(ReleaseMode.release);
    await player.play(AssetSource(asset));
  }

  @override
  Future<void> stopEffects() async {
    await _effects?.stop();
  }

  @override
  Future<void> vibrate() => HapticFeedback.selectionClick();

  @override
  Future<void> dispose() async {
    await Future.wait([
      if (_music != null) _music!.dispose(),
      if (_effects != null) _effects!.dispose(),
    ]);
  }
}
