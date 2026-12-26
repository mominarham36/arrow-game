import 'package:flutter_test/flutter_test.dart';
import 'package:arrow_flow/game/game_engine.dart';
import 'package:arrow_flow/game/level_data.dart';
import 'package:arrow_flow/game/puzzle_solver.dart';

void main() {
  const solver = PuzzleSolver();

  group('Puzzle Solver', () {
    // Test each existing level.
    for (final level in gameLevels) {
      test('Level ${level.number} is solvable', () {
        final result = solver.solve(level);

        expect(result.isSolvable, isTrue);

        expect(result.totalMoves, level.arrows.length);

        expect(result.remainingArrows, 0);

        print(
          'Level ${level.number}: '
          '${result.totalMoves} moves - Solvable',
        );
      });
    }

    test('Solution can be executed by game engine', () {
      for (final level in gameLevels) {
        final solution = solver.solve(level);
        final engine = GameEngine(level);

        for (final position in solution.moves) {
          final move = engine.previewMove(position);

          expect(move, isNotNull);
          expect(move!.success, isTrue);

          engine.releaseArrow(position);
        }

        expect(engine.isWon, isTrue);
        expect(engine.lives, GameEngine.maxLives);
      }
    });

    test('Detect overlapping arrow dependencies', () {
      final level = LevelConfig(
        number: 999,
        boardSize: 5,
        arrows: const [
          GameArrow(
            position: (row: 2, col: 1),
            direction: Direction.right,
            color: ArrowColor.blue,
          ),
          GameArrow(
            position: (row: 2, col: 3),
            direction: Direction.left,
            color: ArrowColor.blue,
          ),
        ],
        turnTiles: {},
        exitGates: {
          (row: 2, col: 5): ArrowColor.blue,
          (row: 2, col: -1): ArrowColor.blue,
        },
      );

      final result = solver.solve(level);

      expect(result.isSolvable, isFalse);
      expect(result.remainingArrows, 2);
    });

    test('Detect incorrect exit gate', () {
      final level = LevelConfig(
        number: 998,
        boardSize: 5,
        arrows: const [
          GameArrow(
            position: (row: 2, col: 2),
            direction: Direction.right,
            color: ArrowColor.blue,
          ),
        ],
        turnTiles: {},
        exitGates: {(row: 2, col: 5): ArrowColor.amber},
      );

      expect(solver.isLevelSolvable(level), isFalse);
    });

    test('Hint returns a valid arrow position', () {
      final engine = GameEngine(gameLevels.first);

      final hint = solver.findHint(engine);

      expect(hint, isNotNull);

      final move = engine.previewMove(hint!);

      expect(move, isNotNull);
      expect(move!.success, isTrue);
    });

    test('Hint works after partial level completion', () {
      final engine = GameEngine(gameLevels.first);

      final firstHint = solver.findHint(engine)!;

      engine.releaseArrow(firstHint);

      final secondHint = solver.findHint(engine);

      expect(secondHint, isNotNull);

      expect(engine.previewMove(secondHint!)!.success, isTrue);
    });

    test('Solver does not modify player progress', () {
      final engine = GameEngine(gameLevels.first);

      final originalArrows = List.of(engine.arrows);
      final originalLives = engine.lives;

      solver.findHint(engine);

      expect(engine.arrows, orderedEquals(originalArrows));
      expect(engine.lives, originalLives);
    });

    test('Completed level does not return hint', () {
      final engine = GameEngine(gameLevels.first);

      final result = solver.solve(engine.level);

      for (final position in result.moves) {
        engine.releaseArrow(position);
      }

      expect(engine.isWon, isTrue);
      expect(solver.findHint(engine), isNull);
    });
  });
}
