import 'package:flutter_test/flutter_test.dart';
import 'package:arrow_flow/game/game_engine.dart';
import 'package:arrow_flow/game/level_data.dart';
import 'package:arrow_flow/game/puzzle_solver.dart';

void main() {
  const solver = PuzzleSolver();

  group('Undo functionality', () {
    test('Undo restores released arrow', () {
      final engine = GameEngine(gameLevels.first);

      final originalArrows = List.of(engine.arrows);

      final hint = solver.findHint(engine)!;

      engine.releaseArrow(hint);

      expect(engine.canUndo, isTrue);

      expect(engine.undoLastMove(), isTrue);

      expect(engine.arrows, orderedEquals(originalArrows));
    });

    test('Undo unavailable before first move', () {
      final engine = GameEngine(gameLevels.first);

      expect(engine.canUndo, isFalse);
      expect(engine.undoLastMove(), isFalse);
    });

    test('Restart clears undo history', () {
      final engine = GameEngine(gameLevels.first);

      final hint = solver.findHint(engine)!;

      engine.releaseArrow(hint);

      engine.restart();

      expect(engine.canUndo, isFalse);
      expect(engine.lives, GameEngine.maxLives);
    });

    test('Undo does not restore lost lives', () {
      final engine = GameEngine(gameLevels.first);

      // Blocked move.
      engine.releaseArrow((row: 2, col: 0));

      expect(engine.lives, 2);

      final hint = solver.findHint(engine)!;

      engine.releaseArrow(hint);

      engine.undoLastMove();

      expect(engine.lives, 2);
    });

    test('New level clears undo history', () {
      final engine = GameEngine(gameLevels.first);

      engine.releaseArrow(solver.findHint(engine)!);

      engine.loadLevel(gameLevels[1]);

      expect(engine.canUndo, isFalse);
    });
  });
}
