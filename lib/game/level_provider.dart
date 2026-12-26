import 'game_engine.dart';
import 'level_data.dart';
import 'level_generator.dart';

class LevelProvider {
  final LevelGenerator generator;

  const LevelProvider({this.generator = const LevelGenerator()});

  LevelConfig getLevel(int levelNumber) {
    if (levelNumber < 1) {
      throw ArgumentError('Level number must be greater than zero.');
    }

    // Load existing handcrafted levels.
    if (levelNumber <= gameLevels.length) {
      return gameLevels[levelNumber - 1];
    }

    // Generate procedural levels.
    return generator.generate(levelNumber);
  }

  String getDifficultyLabel(int levelNumber) {
    if (levelNumber <= gameLevels.length) {
      return 'Tutorial';
    }

    return generator.getDifficulty(levelNumber).label;
  }
}
