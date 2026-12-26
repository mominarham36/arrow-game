import 'game_engine.dart';

GameArrow _arrow(int row, int col, Direction direction, ArrowColor color) {
  return GameArrow(
    position: (row: row, col: col),
    direction: direction,
    color: color,
  );
}

final List<LevelConfig> gameLevels = List.unmodifiable([
  // LEVEL 1
  LevelConfig(
    number: 1,
    boardSize: 5,
    arrows: [
      _arrow(2, 0, Direction.right, ArrowColor.blue),
      _arrow(2, 2, Direction.up, ArrowColor.amber),
      _arrow(4, 3, Direction.down, ArrowColor.blue),
    ],
    turnTiles: {(row: 2, col: 3): Direction.down},
    exitGates: {
      (row: -1, col: 2): ArrowColor.amber,
      (row: 5, col: 3): ArrowColor.blue,
    },
  ),

  // LEVEL 2
  LevelConfig(
    number: 2,
    boardSize: 5,
    arrows: [
      _arrow(2, 0, Direction.right, ArrowColor.blue),
      _arrow(2, 2, Direction.up, ArrowColor.amber),
      _arrow(0, 2, Direction.left, ArrowColor.amber),
    ],
    turnTiles: {},
    exitGates: {
      (row: 2, col: 5): ArrowColor.blue,
      (row: -1, col: 2): ArrowColor.amber,
      (row: 0, col: -1): ArrowColor.amber,
    },
  ),

  // LEVEL 3
  LevelConfig(
    number: 3,
    boardSize: 6,
    arrows: [
      _arrow(1, 0, Direction.right, ArrowColor.blue),
      _arrow(1, 2, Direction.up, ArrowColor.amber),
      _arrow(4, 4, Direction.down, ArrowColor.blue),
      _arrow(0, 2, Direction.right, ArrowColor.amber),
      _arrow(3, 4, Direction.left, ArrowColor.blue),
    ],
    turnTiles: {(row: 1, col: 4): Direction.down},
    exitGates: {
      (row: 6, col: 4): ArrowColor.blue,
      (row: -1, col: 2): ArrowColor.amber,
      (row: 0, col: 6): ArrowColor.amber,
      (row: 3, col: -1): ArrowColor.blue,
    },
  ),

  // LEVEL 4
  LevelConfig(
    number: 4,
    boardSize: 6,
    arrows: [
      _arrow(4, 0, Direction.right, ArrowColor.blue),
      _arrow(4, 2, Direction.down, ArrowColor.amber),
      _arrow(2, 3, Direction.up, ArrowColor.blue),
      _arrow(1, 4, Direction.up, ArrowColor.amber),
      _arrow(1, 5, Direction.right, ArrowColor.blue),
    ],
    turnTiles: {
      (row: 4, col: 3): Direction.up,
      (row: 1, col: 3): Direction.right,
    },
    exitGates: {
      (row: 1, col: 6): ArrowColor.blue,
      (row: 6, col: 2): ArrowColor.amber,
      (row: -1, col: 4): ArrowColor.amber,
    },
  ),

  // LEVEL 5
  LevelConfig(
    number: 5,
    boardSize: 7,
    arrows: [
      _arrow(3, 0, Direction.right, ArrowColor.blue),
      _arrow(3, 2, Direction.down, ArrowColor.amber),
      _arrow(5, 2, Direction.left, ArrowColor.amber),
      _arrow(2, 4, Direction.up, ArrowColor.blue),
      _arrow(1, 5, Direction.down, ArrowColor.amber),
      _arrow(1, 6, Direction.right, ArrowColor.blue),
      _arrow(0, 4, Direction.up, ArrowColor.amber),
    ],
    turnTiles: {
      (row: 3, col: 4): Direction.up,
      (row: 1, col: 4): Direction.right,
    },
    exitGates: {
      (row: 1, col: 7): ArrowColor.blue,
      (row: 7, col: 2): ArrowColor.amber,
      (row: 5, col: -1): ArrowColor.amber,
      (row: 7, col: 5): ArrowColor.amber,
      (row: -1, col: 4): ArrowColor.amber,
    },
  ),
]);
