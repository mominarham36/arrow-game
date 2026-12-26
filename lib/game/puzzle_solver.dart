import 'game_engine.dart';

class PuzzleSolution {
  final bool isSolvable;
  final List<Cell> moves;
  final int remainingArrows;

  PuzzleSolution({
    required this.isSolvable,
    required List<Cell> moves,
    required this.remainingArrows,
  }) : moves = List.unmodifiable(moves);

  int get totalMoves => moves.length;

  Cell? get nextMove {
    return moves.isNotEmpty ? moves.first : null;
  }
}

class PuzzleSolver {
  const PuzzleSolver();

  PuzzleSolution solve(
    LevelConfig level, {
    Iterable<GameArrow>? remainingArrows,
  }) {
    // Temporary engine to avoid modifying
    // the actual player's game.
    final simulation = GameEngine(level);

    if (remainingArrows != null) {
      simulation.arrows
        ..clear()
        ..addAll(remainingArrows);
    }

    final List<Cell> solution = [];

    while (simulation.arrows.isNotEmpty) {
      GameArrow? validArrow;

      // Find the first arrow with a valid route.
      for (final arrow in simulation.arrows) {
        final move = simulation.previewMove(arrow.position);

        if (move != null && move.success) {
          validArrow = arrow;
          break;
        }
      }

      // No arrows can move.
      if (validArrow == null) {
        return PuzzleSolution(
          isSolvable: false,
          moves: solution,
          remainingArrows: simulation.arrows.length,
        );
      }

      solution.add(validArrow.position);

      // Execute the valid move on the temporary board.
      simulation.releaseArrow(validArrow.position);
    }

    return PuzzleSolution(
      isSolvable: true,
      moves: solution,
      remainingArrows: 0,
    );
  }

  bool isLevelSolvable(LevelConfig level) {
    return solve(level).isSolvable;
  }

  Cell? findHint(GameEngine engine) {
    if (engine.isWon || engine.isLost) {
      return null;
    }

    final solution = solve(engine.level, remainingArrows: engine.arrows);

    if (!solution.isSolvable) {
      return null;
    }

    return solution.nextMove;
  }
}
