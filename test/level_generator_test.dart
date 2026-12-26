import 'package:flutter_test/flutter_test.dart';
import 'package:arrow_flow/game/game_engine.dart';
import 'package:arrow_flow/game/level_generator.dart';
import 'package:arrow_flow/game/puzzle_solver.dart';

String levelSignature(LevelConfig level) {
  final arrows = level.arrows.map((arrow) {
    return '${arrow.position.row},'
        '${arrow.position.col},'
        '${arrow.direction.name},'
        '${arrow.color.name}';
  }).toList()..sort();

  final turns = level.turnTiles.entries.map((entry) {
    return '${entry.key.row},'
        '${entry.key.col},'
        '${entry.value.name}';
  }).toList()..sort();

  final gates = level.exitGates.entries.map((entry) {
    return '${entry.key.row},'
        '${entry.key.col},'
        '${entry.value.name}';
  }).toList()..sort();

  return '${level.boardSize}|'
      '${arrows.join(';')}|'
      '${turns.join(';')}|'
      '${gates.join(';')}';
}

void main() {
  const generator = LevelGenerator();
  const solver = PuzzleSolver();

  group('Procedural Level Generator', () {
    test('Generate level 6', () {
      final level = generator.generate(6);

      expect(level.number, 6);
      expect(level.boardSize, 5);
      expect(level.arrows.length, 5);
      expect(level.turnTiles.length, 1);
    });

    test('Difficulty progression is correct', () {
      expect(generator.getDifficulty(9).label, 'Beginner');
      expect(generator.getDifficulty(10).label, 'Easy');
      expect(generator.getDifficulty(20).label, 'Medium');
      expect(generator.getDifficulty(36).label, 'Challenging');
      expect(generator.getDifficulty(61).label, 'Hard');
      expect(generator.getDifficulty(101).label, 'Expert');
      expect(generator.getDifficulty(201).label, 'Master');

      expect(generator.getDifficulty(10).arrowCount, 12);
      expect(generator.getDifficulty(61).arrowCount, 26);
      expect(generator.getDifficulty(201).arrowCount, 35);
    });

    test('Generate level 1000', () {
      final level = generator.generate(1000);

      expect(level.boardSize, 10);
      expect(level.arrows.length, 35);
      expect(solver.isLevelSolvable(level), isTrue);
    });

    test('Generate endless level 50000', () {
      final level = generator.generate(50000);

      expect(level.number, 50000);
      expect(level.boardSize, 10);
      expect(level.arrows.length, 35);

      expect(solver.isLevelSolvable(level), isTrue);
    });

    test('Same level produces the same puzzle', () {
      final first = generator.generate(125);
      final second = generator.generate(125);

      expect(levelSignature(first), levelSignature(second));
    });

    test('Different levels produce different puzzles', () {
      final first = generator.generate(126);
      final second = generator.generate(127);

      expect(levelSignature(first), isNot(levelSignature(second)));
    });

    test('Arrows do not overlap', () {
      final level = generator.generate(1500);

      final positions = level.arrows.map((arrow) => arrow.position).toSet();

      expect(positions.length, level.arrows.length);

      for (final position in positions) {
        expect(level.turnTiles.containsKey(position), isFalse);
      }
    });

    test('Generated solution can be executed', () {
      final level = generator.generate(1500);

      final solution = solver.solve(level);
      final engine = GameEngine(level);

      expect(solution.isSolvable, isTrue);

      for (final position in solution.moves) {
        engine.releaseArrow(position);
      }

      expect(engine.isWon, isTrue);
      expect(engine.lives, GameEngine.maxLives);
    });

    test(
      'Generate and validate 10000 levels',
      () {
        final stopwatch = Stopwatch()..start();

        final Set<String> uniquePuzzles = {};

        int solvedLevels = 0;

        for (int number = 6; number < 10006; number++) {
          final level = generator.generate(number);

          final solution = solver.solve(level);

          final difficulty = generator.getDifficulty(number);

          expect(
            solution.isSolvable,
            isTrue,
            reason: 'Level $number is unsolvable',
          );

          expect(level.arrows.length, difficulty.arrowCount);

          expect(solution.totalMoves, level.arrows.length);

          uniquePuzzles.add(levelSignature(level));

          solvedLevels++;

          if (solvedLevels % 1000 == 0) {
            print('$solvedLevels levels validated...');
          }
        }

        stopwatch.stop();

        print('-----------------------------');
        print('Generated levels: $solvedLevels');
        print('Solvable levels: $solvedLevels');
        print('Unique puzzles: ${uniquePuzzles.length}');
        print(
          'Time taken: '
          '${stopwatch.elapsedMilliseconds} ms',
        );
        print('-----------------------------');

        expect(solvedLevels, 10000);
      },
      timeout: const Timeout(Duration(minutes: 10)),
    );
  });
}
