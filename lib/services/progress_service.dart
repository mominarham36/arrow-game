import 'package:shared_preferences/shared_preferences.dart';

class ProgressService {
  static const String _levelKey = 'highest_unlocked_level';

  final SharedPreferencesAsync _prefs = SharedPreferencesAsync();
  static const String _hintKey = 'remaining_hints';

  static const int initialHints = 3;

  Future<int> loadHighestUnlockedLevel() async {
    final level = await _prefs.getInt(_levelKey);

    if (level == null || level < 1) {
      return 1;
    }

    return level;
  }

  Future<void> unlockLevel(int levelNumber) async {
    final highestLevel = await loadHighestUnlockedLevel();

    // Never overwrite progress with a lower level.
    if (levelNumber > highestLevel) {
      await _prefs.setInt(_levelKey, levelNumber);
    }
  }

  Future<void> resetProgress() async {
    await _prefs.remove(_levelKey);
  }

  Future<int> loadRemainingHints() async {
    final hints = await _prefs.getInt(_hintKey);

    if (hints == null) {
      return initialHints;
    }

    return hints < 0 ? 0 : hints;
  }

  Future<int?> consumeHint() async {
    final hints = await loadRemainingHints();

    if (hints <= 0) {
      return null;
    }

    final remaining = hints - 1;

    await _prefs.setInt(_hintKey, remaining);

    return remaining;
  }
}
