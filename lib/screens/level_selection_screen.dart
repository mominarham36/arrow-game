import 'package:flutter/material.dart';

import '../game/game_screen.dart';
import '../game/level_provider.dart';
import '../services/progress_service.dart';
import '../theme/app_theme.dart';

class LevelSelectionScreen extends StatefulWidget {
  final int highestUnlockedLevel;

  const LevelSelectionScreen({super.key, required this.highestUnlockedLevel});

  @override
  State<LevelSelectionScreen> createState() => _LevelSelectionScreenState();
}

class _LevelSelectionScreenState extends State<LevelSelectionScreen> {
  static const int levelsPerPage = 20;

  final LevelProvider _levelProvider = const LevelProvider();

  final ProgressService _progressService = ProgressService();

  late int _highestUnlockedLevel;

  late int _currentPage;

  @override
  void initState() {
    super.initState();

    _highestUnlockedLevel = widget.highestUnlockedLevel;

    _currentPage = (_highestUnlockedLevel - 1) ~/ levelsPerPage;
  }

  Future<void> openLevel(int levelNumber) async {
    if (levelNumber > _highestUnlockedLevel) {
      return;
    }

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => GameScreen(initialLevel: levelNumber),
      ),
    );

    if (!mounted) return;

    try {
      final level = await _progressService.loadHighestUnlockedLevel();

      if (!mounted) return;

      setState(() {
        _highestUnlockedLevel = level;
      });
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to refresh level progress.')),
      );
    }
  }

  Widget buildLevelTile(int levelNumber) {
    final palette = ArrowFlowPalette.of(context);
    final bool completed = levelNumber < _highestUnlockedLevel;

    final bool current = levelNumber == _highestUnlockedLevel;

    final bool locked = levelNumber > _highestUnlockedLevel;

    final Color backgroundColor = current
        ? palette.arrowBlue
        : completed
        ? palette.turnTile
        : palette.surfaceMuted;

    final Color foregroundColor = current
        ? Colors.white
        : completed
        ? palette.success
        : palette.mutedInk;

    return Semantics(
      button: !locked,
      enabled: !locked,
      label: locked
          ? 'Level $levelNumber, locked'
          : current
          ? 'Level $levelNumber, current level'
          : 'Level $levelNumber, completed',
      child: Material(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: locked ? null : () => openLevel(levelNumber),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '$levelNumber',
                style: TextStyle(
                  color: foregroundColor,
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 3),
              Icon(
                completed
                    ? Icons.check_circle_outline
                    : current
                    ? Icons.play_arrow
                    : Icons.lock_outline,
                color: foregroundColor,
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = ArrowFlowPalette.of(context);
    final start = _currentPage * levelsPerPage + 1;

    final end = start + levelsPerPage - 1;

    // Group levels using the actual difficulty
    // configuration from LevelProvider.
    final Map<String, List<int>> groups = {};

    for (int level = start; level <= end; level++) {
      final difficulty = _levelProvider.getDifficultyLabel(level);

      groups.putIfAbsent(difficulty, () => []).add(level);
    }

    return Scaffold(
      backgroundColor: palette.canvas,

      appBar: AppBar(
        title: const Text('Select Level'),
        backgroundColor: Colors.transparent,
      ),

      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 14,
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.auto_awesome, color: palette.arrowBlue),
                          const SizedBox(width: 10),
                          Text(
                            '${_highestUnlockedLevel - 1} levels completed',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      for (final group in groups.entries) ...[
                        Text(
                          group.key,
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                            color: palette.ink,
                          ),
                        ),

                        const SizedBox(height: 12),

                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: group.value.length,

                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 5,
                                crossAxisSpacing: 10,
                                mainAxisSpacing: 10,
                              ),

                          itemBuilder: (context, index) {
                            return buildLevelTile(group.value[index]);
                          },
                        ),

                        const SizedBox(height: 24),
                      ],
                    ],
                  ),
                ),

                // Page navigation
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        onPressed: _currentPage == 0
                            ? null
                            : () {
                                setState(() {
                                  _currentPage--;
                                });
                              },
                        icon: const Icon(Icons.chevron_left),
                      ),

                      Text('Levels $start – $end'),

                      IconButton(
                        onPressed: () {
                          setState(() {
                            _currentPage++;
                          });
                        },
                        icon: const Icon(Icons.chevron_right),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
