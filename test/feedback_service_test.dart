import 'package:flutter_test/flutter_test.dart';
import 'package:arrow_flow/services/feedback_service.dart';

class FakeSettings implements FeedbackSettings {
  @override
  bool get soundEnabled => true;

  @override
  bool get vibrationEnabled => true;
}

class FakeAudio implements AudioCuePlayer {
  final cues = <FeedbackCue>[];

  @override
  Future<void> play(FeedbackCue cue) async => cues.add(cue);

  @override
  Future<void> dispose() async {}
}

class FakeHaptics implements HapticFeedbackDriver {
  final impacts = <String>[];

  @override
  Future<void> heavyImpact() async => impacts.add('heavy');

  @override
  Future<void> lightImpact() async => impacts.add('light');

  @override
  Future<void> mediumImpact() async => impacts.add('medium');
}

void main() {
  test('final release uses one victory cue and medium haptic', () async {
    final audio = FakeAudio();
    final haptics = FakeHaptics();
    final feedback = FeedbackService(
      settings: FakeSettings(),
      audio: audio,
      haptics: haptics,
    );

    await feedback.release(completesLevel: true);

    expect(audio.cues, [FeedbackCue.victory]);
    expect(haptics.impacts, ['medium']);
  });

  test('blocked final move uses blocked cue and heavy haptic', () async {
    final audio = FakeAudio();
    final haptics = FakeHaptics();
    final feedback = FeedbackService(
      settings: FakeSettings(),
      audio: audio,
      haptics: haptics,
    );

    await feedback.blocked(losesLevel: true);

    expect(audio.cues, [FeedbackCue.blocked]);
    expect(haptics.impacts, ['heavy']);
  });

  test('sound and vibration settings are independent', () async {
    final audio = FakeAudio();
    final haptics = FakeHaptics();
    final feedback = FeedbackService(
      settings: _FakeSettings(sound: false, vibration: true),
      audio: audio,
      haptics: haptics,
    );

    await feedback.release(completesLevel: false);

    expect(audio.cues, isEmpty);
    expect(haptics.impacts, ['light']);
  });
}

class _FakeSettings implements FeedbackSettings {
  const _FakeSettings({required this.sound, required this.vibration});

  final bool sound;
  final bool vibration;

  @override
  bool get soundEnabled => sound;

  @override
  bool get vibrationEnabled => vibration;
}
