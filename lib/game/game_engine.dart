enum Direction { up, right, down, left }

enum ArrowColor { blue, amber }

typedef Cell = ({int row, int col});

class GameArrow {
  final Cell position;
  final Direction direction;
  final ArrowColor color;

  const GameArrow({
    required this.position,
    required this.direction,
    required this.color,
  });
}

class MovePreview {
  final GameArrow arrow;
  final List<Cell> path;
  final bool success;
  final String? failureMessage;

  const MovePreview({
    required this.arrow,
    required this.path,
    required this.success,
    this.failureMessage,
  });
}

class LevelConfig {
  final int number;
  final int boardSize;
  final List<GameArrow> arrows;
  final Map<Cell, Direction> turnTiles;
  final Map<Cell, ArrowColor> exitGates;

  LevelConfig({
    required this.number,
    required this.boardSize,
    required List<GameArrow> arrows,
    required Map<Cell, Direction> turnTiles,
    required Map<Cell, ArrowColor> exitGates,
  }) : arrows = List.unmodifiable(arrows),
       turnTiles = Map.unmodifiable(turnTiles),
       exitGates = Map.unmodifiable(exitGates);
}

class GameEngine {
  static const int maxLives = 3;

  LevelConfig _level;

  int lives = maxLives;

  final List<GameArrow> arrows = [];

  GameEngine(this._level) {
    restart();
  }

  LevelConfig get level => _level;

  int get boardSize => _level.boardSize;

  int get levelNumber => _level.number;

  Map<Cell, Direction> get turnTiles => _level.turnTiles;

  Map<Cell, ArrowColor> get exitGates => _level.exitGates;

  bool get isWon => arrows.isEmpty;

  bool get isLost => lives == 0;

  final List<({GameArrow arrow, int index})> _moveHistory = [];

  bool get canUndo => _moveHistory.isNotEmpty && !isWon && !isLost;

  bool undoLastMove() {
    if (!canUndo) return false;

    final move = _moveHistory.removeLast();

    arrows.insert(move.index, move.arrow);

    return true;
  }

  void loadLevel(LevelConfig level) {
    _level = level;
    restart();
  }

  void restart() {
    lives = maxLives;

    _moveHistory.clear();

    arrows
      ..clear()
      ..addAll(_level.arrows);
  }

  bool isInsideBoard(Cell cell) {
    return cell.row >= 0 &&
        cell.row < boardSize &&
        cell.col >= 0 &&
        cell.col < boardSize;
  }

  Cell nextCell(Cell cell, Direction direction) {
    return switch (direction) {
      Direction.up => (row: cell.row - 1, col: cell.col),

      Direction.right => (row: cell.row, col: cell.col + 1),

      Direction.down => (row: cell.row + 1, col: cell.col),

      Direction.left => (row: cell.row, col: cell.col - 1),
    };
  }

  String? releaseArrow(Cell position) {
    final move = previewMove(position);

    if (move == null) return null;

    if (!move.success) {
      return _invalidMove(move.failureMessage ?? 'Invalid move!');
    }

    final index = arrows.indexOf(move.arrow);

    // Save successful move before removing arrow.
    _moveHistory.add((arrow: move.arrow, index: index));

    arrows.removeAt(index);

    return isWon ? 'Level completed!' : 'Arrow escaped!';
  }

  String _invalidMove(String message) {
    lives--;

    return isLost ? 'Out of lives! Restart the level.' : message;
  }

  MovePreview? previewMove(Cell position) {
    if (isWon || isLost) return null;

    final index = arrows.indexWhere((arrow) => arrow.position == position);

    if (index == -1) return null;

    final arrow = arrows[index];

    Cell current = arrow.position;
    Direction direction = arrow.direction;

    final List<Cell> path = [current];

    final visited = <(Cell, Direction)>{(current, direction)};

    while (true) {
      final next = nextCell(current, direction);

      path.add(next);

      // Check exit gate.
      if (!isInsideBoard(next)) {
        final isCorrectExit = exitGates[next] == arrow.color;

        return MovePreview(
          arrow: arrow,
          path: path,
          success: isCorrectExit,
          failureMessage: isCorrectExit ? null : 'Incorrect exit!',
        );
      }

      // Check collision.
      final blocked = arrows.any(
        (other) => other != arrow && other.position == next,
      );

      if (blocked) {
        return MovePreview(
          arrow: arrow,
          path: path,
          success: false,
          failureMessage: 'Route is blocked!',
        );
      }

      current = next;

      // Apply directional change.
      direction = turnTiles[current] ?? direction;

      if (!visited.add((current, direction))) {
        return MovePreview(
          arrow: arrow,
          path: path,
          success: false,
          failureMessage: 'Circular route!',
        );
      }
    }
  }
}
