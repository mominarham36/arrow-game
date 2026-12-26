import 'package:flutter/material.dart';

import '../game/game_screen.dart';
import '../game/level_provider.dart';
import '../services/progress_service.dart';
import 'level_selection_screen.dart';
import 'settings_screen.dart';
import '../theme/app_theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ProgressService _progressService = ProgressService();

  final LevelProvider _levelProvider = const LevelProvider();

  int _highestUnlockedLevel = 1;

  bool _isLoading = true;

  String? _error;

  @override
  void initState() {
    super.initState();
    loadProgress();
  }

  Future<void> loadProgress() async {
    try {
      final level = await _progressService.loadHighestUnlockedLevel();

      if (!mounted) return;

      setState(() {
        _highestUnlockedLevel = level;
        _isLoading = false;
        _error = null;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _error = 'Unable to load progress.';
      });
    }
  }

  Future<void> continuePlaying() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => GameScreen(initialLevel: _highestUnlockedLevel),
      ),
    );

    if (!mounted) return;

    await loadProgress();
  }

  Future<void> openLevelSelection() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            LevelSelectionScreen(highestUnlockedLevel: _highestUnlockedLevel),
      ),
    );

    if (!mounted) return;

    await loadProgress();
  }

  @override
  Widget build(BuildContext context) {
    final palette = ArrowFlowPalette.of(context);

    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_error != null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_error!),
              FilledButton(onPressed: loadProgress, child: const Text('Retry')),
            ],
          ),
        ),
      );
    }

    final difficulty = _levelProvider.getDifficultyLabel(_highestUnlockedLevel);

    return Scaffold(
      backgroundColor: palette.canvas,

      appBar: AppBar(
        title: Text(
          'ARROW FLOW',
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: palette.mutedInk,
            letterSpacing: 1.8,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_outlined, size: 24),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
            },
          ),
          const SizedBox(width: 12),
        ],
      ),

      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                children: [
                  Container(
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [palette.arrowBlue, palette.turnArrow],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: palette.arrowBlue.withValues(alpha: 0.24),
                          blurRadius: 24,
                          offset: const Offset(0, 12),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.alt_route_rounded,
                      size: 54,
                      color: Colors.white,
                    ),
                  ),

                  const SizedBox(height: 24),

                  Text(
                    'Arrow Flow',
                    style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      fontSize: 42,
                      fontWeight: FontWeight.w800,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    'A relaxing logic puzzle',
                    style: TextStyle(fontSize: 16, color: palette.mutedInk),
                  ),

                  const SizedBox(height: 40),

                  // Progress card
                  SizedBox(
                    width: double.infinity,
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'YOUR PROGRESS',
                              style: Theme.of(context).textTheme.labelMedium
                                  ?.copyWith(
                                    fontSize: 12,
                                    letterSpacing: 1.5,
                                    color: palette.mutedInk,
                                  ),
                            ),

                            const SizedBox(height: 12),

                            Text(
                              'Level $_highestUnlockedLevel',
                              style: Theme.of(context).textTheme.headlineSmall
                                  ?.copyWith(
                                    fontSize: 30,
                                    fontWeight: FontWeight.w800,
                                  ),
                            ),

                            Text(
                              '${_highestUnlockedLevel - 1}'
                              ' levels completed',
                            ),

                            const SizedBox(height: 8),

                            Text(
                              'Difficulty: $difficulty',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: palette.mutedInk,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 28),

                  // Continue playing
                  SizedBox(
                    width: double.infinity,
                    height: 58,
                    child: FilledButton.icon(
                      onPressed: continuePlaying,
                      icon: const Icon(Icons.play_arrow),
                      label: Text(
                        _highestUnlockedLevel == 1
                            ? 'Play'
                            : 'Continue Playing',
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Level selection
                  SizedBox(
                    width: double.infinity,
                    height: 58,
                    child: OutlinedButton.icon(
                      onPressed: openLevelSelection,
                      icon: const Icon(Icons.grid_view),
                      label: const Text('Select Level'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
