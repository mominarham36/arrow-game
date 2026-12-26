import 'game_engine.dart';
import 'puzzle_solver.dart';

class DifficultyConfig {
  final String label;
  final int boardSize;
  final int arrowCount;
  final int turnTileCount;

  const DifficultyConfig({
    required this.label,
    required this.boardSize,
    required this.arrowCount,
    required this.turnTileCount,
  });
}

typedef _Candidate = ({Cell start, Direction direction, List<Cell> path});

class LevelGenerator {
  static const int generatorVersion = 3;

  final PuzzleSolver solver;

  const LevelGenerator({this.solver = const PuzzleSolver()});

  DifficultyConfig getDifficulty(int levelNumber) {
    if (levelNumber <= 9) {
      return const DifficultyConfig(
        label: 'Beginner',
        boardSize: 5,
        arrowCount: 5,
        turnTileCount: 1,
      );
    }

    if (levelNumber <= 19) {
      return const DifficultyConfig(
        label: 'Easy',
        boardSize: 5,
        arrowCount: 12,
        turnTileCount: 2,
      );
    }

    if (levelNumber <= 35) {
      return const DifficultyConfig(
        label: 'Medium',
        boardSize: 6,
        arrowCount: 16,
        turnTileCount: 3,
      );
    }

    if (levelNumber <= 60) {
      return const DifficultyConfig(
        label: 'Challenging',
        boardSize: 7,
        arrowCount: 21,
        turnTileCount: 4,
      );
    }

    if (levelNumber <= 100) {
      return const DifficultyConfig(
        label: 'Hard',
        boardSize: 8,
        arrowCount: 26,
        turnTileCount: 5,
      );
    }

    if (levelNumber <= 200) {
      return const DifficultyConfig(
        label: 'Expert',
        boardSize: 9,
        arrowCount: 30,
        turnTileCount: 6,
      );
    }

    return const DifficultyConfig(
      label: 'Master',
      boardSize: 10,
      arrowCount: 35,
      turnTileCount: 7,
    );
  }

  LevelConfig generate(int levelNumber) {
    if (levelNumber < 6) {
      throw ArgumentError('Procedural levels start from level 6.');
    }

    final random = _StableRandom(levelNumber);
    final difficulty = getDifficulty(levelNumber);

    final int size = difficulty.boardSize;

    final List<GameArrow> arrows = [];

    final Set<Cell> occupied = {};

    final Map<Cell, Direction> turnTiles = {};

    final Map<Cell, ArrowColor> exitGates = {};

    final Set<Cell> existingRouteCells = {};

    final List<Cell> allCells = [
      for (int row = 0; row < size; row++)
        for (int col = 0; col < size; col++) (row: row, col: col),
    ];

    // Step 1: Generate directional turn tiles.
    // Keep boundary cells free for exit routes.
    while (turnTiles.length < difficulty.turnTileCount) {
      final cell = (
        row: 1 + random.nextInt(size - 2),
        col: 1 + random.nextInt(size - 2),
      );

      turnTiles.putIfAbsent(cell, () => random.pick(Direction.values));
    }

    // Step 2: Generate arrows with valid routes.
    while (arrows.length < difficulty.arrowCount) {
      final candidate = _findCandidate(
        size: size,
        allCells: allCells,
        occupied: occupied,
        turnTiles: turnTiles,
        existingRouteCells: existingRouteCells,
        random: random,
      );

      if (candidate == null) {
        throw StateError('Unable to place arrow for level $levelNumber');
      }

      final exit = candidate.path.last;

      // Reuse the existing gate color when necessary.
      final color = exitGates.putIfAbsent(
        exit,
        () => random.pick(ArrowColor.values),
      );

      arrows.add(
        GameArrow(
          position: candidate.start,
          direction: candidate.direction,
          color: color,
        ),
      );

      occupied.add(candidate.start);

      // Store route cells to encourage dependencies
      // when placing subsequent arrows.
      existingRouteCells.addAll(
        candidate.path.where((cell) => _isInsideBoard(cell, size)),
      );
    }

    final level = LevelConfig(
      number: levelNumber,
      boardSize: size,
      arrows: arrows.reversed.toList(),
      turnTiles: turnTiles,
      exitGates: exitGates,
    );

    // Step 3: Final solver validation.
    if (!solver.isLevelSolvable(level)) {
      throw StateError('Generated level $levelNumber is unsolvable.');
    }

    return level;
  }

  _Candidate? _findCandidate({
    required int size,
    required List<Cell> allCells,
    required Set<Cell> occupied,
    required Map<Cell, Direction> turnTiles,
    required Set<Cell> existingRouteCells,
    required _StableRandom random,
  }) {
    final availableCells = allCells.where((cell) {
      return !occupied.contains(cell) && !turnTiles.containsKey(cell);
    }).toList();

    if (availableCells.isEmpty) {
      return null;
    }

    // Prefer positions blocking existing routes.
    // This creates more interesting dependencies.
    final preferredCells = availableCells
        .where(existingRouteCells.contains)
        .toList();

    _Candidate? tryCell(Cell start) {
      final offset = random.nextInt(Direction.values.length);

      for (int i = 0; i < Direction.values.length; i++) {
        final direction =
            Direction.values[(offset + i) % Direction.values.length];

        final path = _traceRoute(
          start: start,
          direction: direction,
          size: size,
          occupied: occupied,
          turnTiles: turnTiles,
        );

        if (path != null) {
          return (start: start, direction: direction, path: path);
        }
      }

      return null;
    }

    // First try dependency-producing positions.
    if (preferredCells.isNotEmpty) {
      for (int i = 0; i < 20; i++) {
        final candidate = tryCell(random.pick(preferredCells));

        if (candidate != null) {
          return candidate;
        }
      }
    }

    // Try other random positions.
    for (int i = 0; i < 30; i++) {
      final candidate = tryCell(random.pick(availableCells));

      if (candidate != null) {
        return candidate;
      }
    }

    // Exhaustive fallback avoids relying entirely
    // on random attempts.
    for (final cell in availableCells) {
      final candidate = tryCell(cell);

      if (candidate != null) {
        return candidate;
      }
    }

    return null;
  }

  List<Cell>? _traceRoute({
    required Cell start,
    required Direction direction,
    required int size,
    required Set<Cell> occupied,
    required Map<Cell, Direction> turnTiles,
  }) {
    Cell current = start;
    Direction currentDirection = direction;

    final List<Cell> path = [];

    final visited = <(Cell, Direction)>{(current, currentDirection)};

    while (true) {
      final next = _nextCell(current, currentDirection);

      path.add(next);

      // Valid exit found.
      if (!_isInsideBoard(next, size)) {
        return path;
      }

      // Route is blocked.
      if (occupied.contains(next)) {
        return null;
      }

      current = next;

      currentDirection = turnTiles[current] ?? currentDirection;

      // Reject circular movement.
      if (!visited.add((current, currentDirection))) {
        return null;
      }
    }
  }

  bool _isInsideBoard(Cell cell, int size) {
    return cell.row >= 0 && cell.row < size && cell.col >= 0 && cell.col < size;
  }

  Cell _nextCell(Cell cell, Direction direction) {
    return switch (direction) {
      Direction.up => (row: cell.row - 1, col: cell.col),

      Direction.right => (row: cell.row, col: cell.col + 1),

      Direction.down => (row: cell.row + 1, col: cell.col),

      Direction.left => (row: cell.row, col: cell.col - 1),
    };
  }
}

// Deterministic random number generator.
class _StableRandom {
  int _state;

  _StableRandom(int seed) : _state = (seed % 2147483646) + 1;

  int nextInt(int max) {
    if (max <= 0) {
      throw ArgumentError('max must be positive');
    }

    _state = (_state * 48271) % 2147483647;

    return _state % max;
  }

  T pick<T>(List<T> items) {
    return items[nextInt(items.length)];
  }
}
