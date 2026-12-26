import 'package:flutter/material.dart';
import 'game_engine.dart';
import 'dart:async';
import 'level_provider.dart';
import '../services/progress_service.dart';
import '../services/feedback_service.dart';
import 'puzzle_solver.dart';
import '../screens/game_result_screen.dart';
import '../theme/app_theme.dart';

class GameScreen extends StatefulWidget {
  final int? initialLevel;

  const GameScreen({super.key, this.initialLevel});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _moveController;
  final ProgressService _progressService = ProgressService();
  final FeedbackService _feedbackService = FeedbackService();

  bool _isLoadingProgress = true;

  bool _isSavingProgress = false;

  int _highestUnlockedLevel = 1;

  MovePreview? _activeMove;

  bool get isAnimating => _activeMove != null;

  final PuzzleSolver _puzzleSolver = const PuzzleSolver();

  int _remainingHints = 0;

  Cell? _hintCell;

  bool _hintsReady = false;

  bool _isUsingHint = false;

  @override
  void initState() {
    super.initState();

    _moveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    _restoreProgress();
    _loadHints();
  }

  Future<void> _loadHints() async {
    try {
      final hints = await _progressService.loadRemainingHints();

      if (!mounted) return;

      setState(() {
        _remainingHints = hints;
        _hintsReady = true;
      });
    } catch (error) {
      debugPrint('Unable to load hints: $error');
    }
  }

  @override
  void dispose() {
    _moveController.dispose();
    unawaited(_feedbackService.dispose());
    super.dispose();
  }

  Color getDifficultyColor(String difficulty, ArrowFlowPalette palette) {
    return switch (difficulty) {
      'Tutorial' => palette.mutedInk,
      'Beginner' => palette.success,
      'Easy' => palette.turnArrow,
      'Medium' => palette.warning,
      'Hard' => palette.danger,
      'Expert' => palette.arrowBlue,
      'Master' => palette.ink,
      'Challenging' => palette.warning,
      _ => palette.mutedInk,
    };
  }

  void nextLevel() {
    if (!mounted || !engine.isWon || _isSavingProgress) {
      return;
    }

    try {
      final nextLevelNumber = engine.levelNumber + 1;

      final nextLevelConfig = _levelProvider.getLevel(nextLevelNumber);

      setState(() {
        engine.loadLevel(nextLevelConfig);

        _hintCell = null;

        message = 'Release the arrows through their exits.';
      });
    } catch (error) {
      setState(() {
        message = 'Unable to load next level. Try again.';
      });

      debugPrint('Level generation error: $error');
    }
  }

  static const LevelProvider _levelProvider = LevelProvider();

  final GameEngine engine = GameEngine(_levelProvider.getLevel(1));

  String message = 'Release the arrows through their exits.';

  Future<void> undoMove() async {
    if (isAnimating || _isUsingHint || _isSavingProgress || !engine.canUndo) {
      return;
    }

    setState(() {
      if (engine.undoLastMove()) {
        _hintCell = null;
        message = 'Last move restored!';
      }
    });

    await _feedbackService.undoUsed();
  }

  void restartGame() {
    if (isAnimating || _isUsingHint || _isSavingProgress) {
      return;
    }

    setState(() {
      engine.restart();

      _hintCell = null;

      message = 'Release the arrows through their exits.';
    });
  }

  Future<void> _restoreProgress() async {
    try {
      final savedLevel = await _progressService.loadHighestUnlockedLevel();

      final requestedLevel = widget.initialLevel ?? savedLevel;

      // Prevent access to locked levels.
      final levelToLoad = requestedLevel > 0 && requestedLevel <= savedLevel
          ? requestedLevel
          : savedLevel;

      final level = _levelProvider.getLevel(levelToLoad);

      if (!mounted) return;

      setState(() {
        _highestUnlockedLevel = savedLevel;

        engine.loadLevel(level);

        _isLoadingProgress = false;
      });
    } catch (error) {
      debugPrint('Unable to restore progress: $error');

      if (!mounted) return;

      setState(() {
        _isLoadingProgress = false;
        message = 'Unable to restore saved progress.';
      });
    }
  }

  Future<void> _saveProgress(int unlockedLevel) async {
    try {
      await _progressService.unlockLevel(unlockedLevel);

      if (!mounted) return;

      setState(() {
        if (unlockedLevel > _highestUnlockedLevel) {
          _highestUnlockedLevel = unlockedLevel;
        }
      });

      debugPrint('Saved progress: Level $_highestUnlockedLevel');
    } catch (error) {
      debugPrint('Unable to save progress: $error');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Progress could not be saved.')),
      );
    }
  }

  Future<void> useHint() async {
    if (isAnimating ||
        _isUsingHint ||
        !_hintsReady ||
        engine.isWon ||
        engine.isLost) {
      return;
    }

    // Do not charge again for an existing hint.
    if (_hintCell != null) {
      setState(() {
        message = 'Tap the highlighted arrow.';
      });

      return;
    }

    if (_remainingHints <= 0) {
      setState(() {
        message = 'No free hints remaining.';
      });

      return;
    }

    final hint = _puzzleSolver.findHint(engine);

    if (hint == null) {
      setState(() {
        message = 'No valid hint available.';
      });

      return;
    }

    setState(() {
      _isUsingHint = true;
    });

    try {
      final remaining = await _progressService.consumeHint();

      if (!mounted) return;

      setState(() {
        if (remaining == null) {
          _remainingHints = 0;
          message = 'No free hints remaining.';
          return;
        }

        _remainingHints = remaining;
        _hintCell = hint;

        message = 'Tap the highlighted arrow.';
      });

      if (remaining != null) {
        await _feedbackService.hintUsed();
      }
    } catch (error) {
      if (!mounted) return;

      setState(() {
        message = 'Unable to use hint. Try again.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isUsingHint = false;
        });
      }
    }
  }

  Future<void> handleTap(Offset position, double boardWidth) async {
    if (isAnimating ||
        _isLoadingProgress ||
        _isSavingProgress ||
        _isUsingHint ||
        engine.isWon ||
        engine.isLost) {
      return;
    }

    final cellSize = (boardWidth - BoardPainter.inset * 2) / engine.boardSize;

    final row = ((position.dy - BoardPainter.inset) / cellSize).floor();

    final col = ((position.dx - BoardPainter.inset) / cellSize).floor();

    final cell = (row: row, col: col);

    if (!engine.isInsideBoard(cell)) return;

    final move = engine.previewMove(cell);

    if (move == null) return;

    // Calculate animation duration.
    final steps = move.path.length - 1;

    final duration = move.success ? steps * 100 : steps * 180;

    _moveController.duration = Duration(
      milliseconds: duration.clamp(220, 1800).toInt(),
    );

    setState(() {
      _activeMove = move;

      if (_hintCell == cell) {
        _hintCell = null;
      }

      message = '';
    });

    try {
      await _moveController.forward(from: 0).orCancel;
    } on TickerCanceled {
      return;
    }

    if (!mounted) return;

    // Update the game only after animation completes.
    setState(() {
      final result = engine.releaseArrow(cell);

      _activeMove = null;

      if (result != null) {
        message = result;
      }

      _isSavingProgress = engine.isWon;
    });

    if (move.success) {
      await _feedbackService.release(completesLevel: engine.isWon);
    } else {
      await _feedbackService.blocked(losesLevel: engine.isLost);
    }

    // Save progress after level completion.
    if (engine.isWon) {
      final completedLevel = engine.levelNumber;

      await _saveProgress(completedLevel + 1);

      if (!mounted) return;

      setState(() {
        _isSavingProgress = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = ArrowFlowPalette.of(context);
    if (_isLoadingProgress) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (engine.isWon || engine.isLost) {
      return PopScope(
        canPop: !_isSavingProgress,
        child: GameResultScreen(
          won: engine.isWon,
          levelNumber: engine.levelNumber,
          lives: engine.lives,
          totalArrows: engine.level.arrows.length,
          remainingArrows: engine.arrows.length,
          isSaving: _isSavingProgress,
          message: message,
          onNextLevel: nextLevel,
          onRetry: restartGame,
          onBack: () {
            Navigator.of(context).maybePop();
          },
        ),
      );
    }
    final difficulty = _levelProvider.getDifficultyLabel(engine.levelNumber);

    final difficultyColor = getDifficultyColor(difficulty, palette);
    return PopScope(
      canPop: !_isSavingProgress && !_isUsingHint,
      child: Scaffold(
        backgroundColor: palette.canvas,

        appBar: AppBar(),

        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  children: [
                    Text(
                      'Arrow Flow',
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(fontSize: 32, fontWeight: FontWeight.w800),
                    ),

                    const SizedBox(height: 24),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'LEVEL ${engine.levelNumber}',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.8,
                            color: palette.mutedInk,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Icon(Icons.circle, size: 6, color: difficultyColor),
                        const SizedBox(width: 10),
                        Text(
                          '${engine.arrows.length} arrows left',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: palette.mutedInk,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: difficultyColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        difficulty,
                        style: TextStyle(
                          color: difficultyColor,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    Card(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.favorite_rounded, color: palette.danger),
                            const SizedBox(width: 8),
                            Text(
                              '${engine.lives}/${GameEngine.maxLives} lives',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Puzzle board
                    AspectRatio(
                      aspectRatio: 1,
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          return Semantics(
                            label:
                                'Puzzle board, level ${engine.levelNumber}, '
                                '${engine.arrows.length} arrows remaining',
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTapDown: (details) {
                                handleTap(
                                  details.localPosition,
                                  constraints.maxWidth,
                                );
                              },
                              child: AnimatedBuilder(
                                animation: _moveController,
                                builder: (context, child) {
                                  return CustomPaint(
                                    painter: BoardPainter(
                                      engine,
                                      palette: palette,
                                      activeMove: _activeMove,
                                      progress: _moveController.value,
                                      hintCell: _hintCell,
                                    ),
                                    child: child,
                                  );
                                },
                                child: const SizedBox.expand(),
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: 24),

                    Text(
                      message,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: engine.isWon
                            ? palette.success
                            : engine.isLost
                            ? palette.danger
                            : palette.mutedInk,
                      ),
                    ),

                    const SizedBox(height: 24),

                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        // Undo button
                        OutlinedButton.icon(
                          onPressed:
                              isAnimating || _isUsingHint || !engine.canUndo
                              ? null
                              : undoMove,
                          icon: const Icon(Icons.undo),
                          label: const Text('Undo'),
                        ),

                        // Hint button
                        OutlinedButton.icon(
                          onPressed:
                              isAnimating ||
                                  _isUsingHint ||
                                  !_hintsReady ||
                                  engine.isWon ||
                                  engine.isLost
                              ? null
                              : useHint,
                          icon: const Icon(Icons.lightbulb_outline),
                          label: Text(
                            _hintsReady
                                ? 'Hint ($_remainingHints)'
                                : 'Hint (...)',
                          ),
                        ),

                        // Restart button
                        OutlinedButton.icon(
                          onPressed: isAnimating || _isUsingHint || engine.isWon
                              ? null
                              : restartGame,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Restart'),
                        ),
                      ],
                    ),
                    if (engine.isWon) ...[
                      const SizedBox(height: 12),
                      FilledButton.icon(
                        onPressed: _isSavingProgress ? null : nextLevel,
                        icon: const Icon(Icons.arrow_forward),
                        label: const Text('Next Level'),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class BoardPainter extends CustomPainter {
  static const double inset = 24;

  final GameEngine engine;

  final ArrowFlowPalette palette;

  final MovePreview? activeMove;

  final double progress;

  final Cell? hintCell;

  BoardPainter(
    this.engine, {
    this.palette = ArrowFlowPalette.light,
    this.activeMove,
    this.progress = 0.0,
    this.hintCell,
  });

  Color arrowColor(ArrowColor color) {
    return switch (color) {
      ArrowColor.blue => palette.arrowBlue,
      ArrowColor.amber => palette.arrowAmber,
    };
  }

  Offset directionVector(Direction direction) {
    return switch (direction) {
      Direction.up => const Offset(0, -1),
      Direction.right => const Offset(1, 0),
      Direction.down => const Offset(0, 1),
      Direction.left => const Offset(-1, 0),
    };
  }

  Direction getMovementDirection(Cell from, Cell to) {
    if (to.row < from.row) {
      return Direction.up;
    }

    if (to.row > from.row) {
      return Direction.down;
    }

    if (to.col < from.col) {
      return Direction.left;
    }

    return Direction.right;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final boardWidth = size.width - inset * 2;

    final cellSize = boardWidth / engine.boardSize;

    Offset cellCenter(Cell cell) {
      final x = inset + (cell.col + 0.5) * cellSize;
      final y = inset + (cell.row + 0.5) * cellSize;

      return Offset(
        x.clamp(8.0, size.width - 8.0).toDouble(),
        y.clamp(8.0, size.height - 8.0).toDouble(),
      );
    }

    final boardRect = Rect.fromLTWH(inset, inset, boardWidth, boardWidth);

    // Board background
    canvas.drawRRect(
      RRect.fromRectAndRadius(boardRect, const Radius.circular(16)),
      Paint()..color = palette.board,
    );

    // Grid
    final gridPaint = Paint()
      ..color = palette.grid
      ..strokeWidth = 1;

    for (int i = 0; i <= engine.boardSize; i++) {
      final offset = inset + i * cellSize;

      canvas.drawLine(
        Offset(offset, inset),
        Offset(offset, inset + boardWidth),
        gridPaint,
      );

      canvas.drawLine(
        Offset(inset, offset),
        Offset(inset + boardWidth, offset),
        gridPaint,
      );
    }

    // Directional turn tiles
    for (final entry in engine.turnTiles.entries) {
      final center = cellCenter(entry.key);

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: center,
            width: cellSize * 0.75,
            height: cellSize * 0.75,
          ),
          const Radius.circular(10),
        ),
        Paint()..color = palette.turnTile,
      );

      drawArrow(
        canvas,
        center,
        entry.value,
        cellSize * 0.45,
        palette.turnArrow,
      );
    }

    // Exit gates on all four sides.
    for (final entry in engine.exitGates.entries) {
      final cell = entry.key;

      final color = arrowColor(entry.value);

      late Rect gateRect;

      // Top exit
      if (cell.row < 0) {
        gateRect = Rect.fromCenter(
          center: Offset(inset + (cell.col + 0.5) * cellSize, inset - 8),
          width: cellSize * 0.65,
          height: 10,
        );
      }
      // Bottom exit
      else if (cell.row >= engine.boardSize) {
        gateRect = Rect.fromCenter(
          center: Offset(
            inset + (cell.col + 0.5) * cellSize,
            inset + boardWidth + 8,
          ),
          width: cellSize * 0.65,
          height: 10,
        );
      }
      // Left exit
      else if (cell.col < 0) {
        gateRect = Rect.fromCenter(
          center: Offset(inset - 8, inset + (cell.row + 0.5) * cellSize),
          width: 10,
          height: cellSize * 0.65,
        );
      }
      // Right exit
      else if (cell.col >= engine.boardSize) {
        gateRect = Rect.fromCenter(
          center: Offset(
            inset + boardWidth + 8,
            inset + (cell.row + 0.5) * cellSize,
          ),
          width: 10,
          height: cellSize * 0.65,
        );
      } else {
        continue;
      }

      canvas.drawRRect(
        RRect.fromRectAndRadius(gateRect, const Radius.circular(5)),
        Paint()..color = color,
      );
    }

    // Highlight the recommended arrow.
    if (hintCell != null) {
      final center = cellCenter(hintCell!);

      final highlightRect = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: center,
          width: cellSize * 0.85,
          height: cellSize * 0.85,
        ),
        const Radius.circular(10),
      );

      // Yellow highlight background.
      canvas.drawRRect(
        highlightRect,
        Paint()..color = palette.hint.withValues(alpha: 0.25),
      );

      // Highlight border.
      canvas.drawRRect(
        highlightRect,
        Paint()
          ..color = palette.hint
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5,
      );
    }
    // Draw stationary arrows.
    for (final arrow in engine.arrows) {
      if (activeMove?.arrow == arrow) {
        continue;
      }

      drawArrow(
        canvas,
        cellCenter(arrow.position),
        arrow.direction,
        cellSize * 0.60,
        arrowColor(arrow.color),
      );
    }

    // Draw the currently moving arrow.
    final move = activeMove;

    if (move != null && move.path.length >= 2) {
      final path = move.path;
      final segments = path.length - 1;

      double distance;

      if (move.success) {
        distance = progress * segments;
      } else {
        // Move towards the obstacle and return.
        final bounceProgress = progress <= 0.5
            ? progress * 2
            : (1 - progress) * 2;

        distance = bounceProgress * (segments - 0.45);
      }

      final segment = distance.floor().clamp(0, segments - 1).toInt();

      final segmentProgress = (distance - segment).clamp(0.0, 1.0).toDouble();

      final from = path[segment];
      final to = path[segment + 1];

      final animatedPosition = Offset.lerp(
        cellCenter(from),
        cellCenter(to),
        segmentProgress,
      )!;

      final direction = getMovementDirection(from, to);

      drawArrow(
        canvas,
        animatedPosition,
        direction,
        cellSize * 0.60,
        arrowColor(move.arrow.color),
      );
    }
  }

  void drawArrow(
    Canvas canvas,
    Offset center,
    Direction direction,
    double length,
    Color color,
  ) {
    final vector = directionVector(direction);

    final perpendicular = Offset(-vector.dy, vector.dx);

    final start = center - vector * (length / 2);
    final end = center + vector * (length / 2);

    final paint = Paint()
      ..color = color
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawLine(start, end, paint);

    final head = length * 0.28;

    canvas.drawLine(end, end - vector * head + perpendicular * head, paint);

    canvas.drawLine(end, end - vector * head - perpendicular * head, paint);
  }

  @override
  bool shouldRepaint(covariant BoardPainter oldDelegate) {
    return true;
  }
}
