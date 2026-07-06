import 'dart:async';
import 'package:audioplayers/audioplayers.dart';

class AudioManager {
  final List<AudioPlayer> _players = [];
  AudioPlayer? _bgmPlayer;
  double _bgmVolume = 0.35;
  final double _sfxVolume = 0.5;
  int _poolIndex = 0;
  static const int _poolSize = 6;
  bool _initialized = false;
  bool sfxEnabled = true;

  AudioContext _audioContext() => AudioContext(
    android: AudioContextAndroid(
      isSpeakerphoneOn: false,
      stayAwake: false,
      contentType: AndroidContentType.music,
      usageType: AndroidUsageType.media,
      audioFocus: AndroidAudioFocus.none,
    ),
    iOS: AudioContextIOS(
      category: AVAudioSessionCategory.playback,
      options: const {AVAudioSessionOptions.mixWithOthers},
    ),
  );

  AudioPlayer _getPoolPlayer() {
    if (_players.length < _poolSize) {
      final p = AudioPlayer();
      p.setAudioContext(_audioContext()).catchError((_) {});
      p.setReleaseMode(ReleaseMode.stop);
      _players.add(p);
      return p;
    }
    _poolIndex = (_poolIndex + 1) % _poolSize;
    return _players[_poolIndex];
  }

  Future<void> init() async {
    if (_initialized) return;
    try {
      await AudioPlayer.global.setAudioContext(_audioContext());
      _initialized = true;
    } catch (_) {}
  }

  Future<void> _ensureBgm() async {
    if (_bgmPlayer == null) {
      try {
        _bgmPlayer = AudioPlayer();
        _bgmPlayer!.setAudioContext(_audioContext()).catchError((_) {});
        await _bgmPlayer!.setReleaseMode(ReleaseMode.loop);
        await _bgmPlayer!.setVolume(_bgmVolume);
      } catch (_) {
        _bgmPlayer?.dispose();
        _bgmPlayer = null;
      }
    }
  }

  Future<void> startBgm() async {
    await _ensureBgm();
    try {
      await _bgmPlayer!.stop();
      await _bgmPlayer!.play(AssetSource('audio/bgm.wav'));
    } catch (_) {}
  }

  Future<void> stopBgm() async {
    try {
      await _bgmPlayer?.stop();
    } catch (_) {}
  }

  Future<void> pauseBgm() async {
    try {
      await _bgmPlayer?.pause();
    } catch (_) {}
  }

  Future<void> resumeBgm() async {
    await _ensureBgm();
    try {
      await _bgmPlayer!.resume();
    } catch (_) {}
  }

  Future<void> setBgmVolume(double v) async {
    _bgmVolume = v;
    if (_bgmPlayer != null) {
      try {
        await _bgmPlayer!.setVolume(v);
      } catch (_) {}
    }
  }

  Future<void> playSfx(String filename, {double? volume}) async {
    if (!_initialized || !sfxEnabled) return;
    try {
      final player = _getPoolPlayer();
      await player.stop();
      await player.setVolume(volume ?? _sfxVolume);
      await player.play(AssetSource('audio/$filename'));
    } catch (_) {}
  }

  void playJump() => playSfx('jump.wav', volume: 0.4);
  void playPickup() => playSfx('pickup.wav', volume: 0.4);
  void playHit() => playSfx('hit.wav', volume: 0.45);
  void playDeath() => playSfx('death.wav', volume: 0.5);
  void playSkillReady() => playSfx('skill_ready.wav', volume: 0.4);
  void playSkillUse() => playSfx('skill_use.wav', volume: 0.5);
  void playLevelUp() => playSfx('level_up.wav', volume: 0.5);
  void playCombo() => playSfx('combo.wav', volume: 0.35);
  void playWallBounce() => playSfx('wall_bounce.wav', volume: 0.3);
  void playStart() => playSfx('start.wav', volume: 0.4);
  void playBuy() => playSfx('buy.wav', volume: 0.5);
  void playShopOpen() => playSfx('shop_open.wav', volume: 0.4);
  void playShopClose() => playSfx('shop_close.wav', volume: 0.35);
  void playHeartLost() => playSfx('heart_lost.wav', volume: 0.45);
  void playButtonTap() => playSfx('button_tap.wav', volume: 0.25);
  void playBestScore() => playSfx('best_score.wav', volume: 0.5);
  void playMistWarning() => playSfx('mist_warning.wav', volume: 0.4);

  void dispose() {
    for (final player in _players) {
      player.dispose();
    }
    _players.clear();
    _bgmPlayer?.dispose();
    _bgmPlayer = null;
  }
}
