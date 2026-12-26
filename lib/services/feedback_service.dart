import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

import 'settings_controller.dart';

enum FeedbackCue { release, blocked, victory }

abstract interface class FeedbackSettings {
  bool get soundEnabled;
  bool get vibrationEnabled;
}

abstract interface class AudioCuePlayer {
  Future<void> play(FeedbackCue cue);
  Future<void> dispose();
}

class AssetAudioCuePlayer implements AudioCuePlayer {
  AssetAudioCuePlayer({AudioPlayer? player})
    : _player = player ?? AudioPlayer();

  final AudioPlayer _player;

  static const Map<FeedbackCue, String> _assets = {
    FeedbackCue.release: 'sounds/release.wav',
    FeedbackCue.blocked: 'sounds/blocked.wav',
    FeedbackCue.victory: 'sounds/victory.wav',
  };

  @override
  Future<void> play(FeedbackCue cue) {
    return _player.play(AssetSource(_assets[cue]!));
  }

  @override
  Future<void> dispose() => _player.dispose();
}

abstract interface class HapticFeedbackDriver {
  Future<void> lightImpact();
  Future<void> mediumImpact();
  Future<void> heavyImpact();
}

class SystemHapticFeedbackDriver implements HapticFeedbackDriver {
  const SystemHapticFeedbackDriver();

  @override
  Future<void> lightImpact() => HapticFeedback.lightImpact();

  @override
  Future<void> mediumImpact() => HapticFeedback.mediumImpact();

  @override
  Future<void> heavyImpact() => HapticFeedback.heavyImpact();
}

class FeedbackService {
  FeedbackService({
    FeedbackSettings? settings,
    AudioCuePlayer? audio,
    HapticFeedbackDriver? haptics,
  }) : _settings = settings ?? SettingsController.instance,
       _audio = audio ?? AssetAudioCuePlayer(),
       _haptics = haptics ?? const SystemHapticFeedbackDriver();

  final FeedbackSettings _settings;
  final AudioCuePlayer _audio;
  final HapticFeedbackDriver _haptics;

  Future<void> release({required bool completesLevel}) async {
    if (completesLevel) {
      await _playAudio(FeedbackCue.victory);
      await _impact(_haptics.mediumImpact);
      return;
    }

    await _playAudio(FeedbackCue.release);
    await _impact(_haptics.lightImpact);
  }

  Future<void> blocked({required bool losesLevel}) async {
    await _playAudio(FeedbackCue.blocked);
    await _impact(losesLevel ? _haptics.heavyImpact : _haptics.mediumImpact);
  }

  Future<void> hintUsed() => _impact(_haptics.lightImpact);

  Future<void> undoUsed() => _impact(_haptics.lightImpact);

  Future<void> dispose() async {
    try {
      await _audio.dispose();
    } catch (_) {
      // Audio cleanup is optional and must not affect navigation.
    }
  }

  Future<void> _playAudio(FeedbackCue cue) async {
    if (!_settings.soundEnabled) return;

    try {
      await _audio.play(cue);
    } catch (_) {
      // Feedback is optional and must never interrupt a move.
    }
  }

  Future<void> _impact(Future<void> Function() impact) async {
    if (!_settings.vibrationEnabled) return;

    try {
      await impact();
    } catch (_) {
      // Haptics are unavailable on some platforms and must be non-fatal.
    }
  }
}
