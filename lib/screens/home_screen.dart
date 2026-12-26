import 'package:flutter/material.dart';

import '../game/game_screen.dart';
import '../game/level_provider.dart';
import '../services/progress_service.dart';
import 'level_selection_screen.dart';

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
      backgroundColor: const Color(0xFFF5F7FB),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                children: [
                  Container(
                    width: 110,
                    height: 110,
                    decoration: BoxDecoration(
                      color: const Color(0xFF253455),
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: const Icon(
                      Icons.alt_route_rounded,
                      size: 65,
                      color: Colors.white,
                    ),
                  ),

                  const SizedBox(height: 24),

                  const Text(
                    'Arrow Flow',
                    style: TextStyle(
                      fontSize: 42,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF253455),
                    ),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'A relaxing logic puzzle',
                    style: TextStyle(fontSize: 16, color: Colors.blueGrey),
                  ),

                  const SizedBox(height: 40),

                  // Progress card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE3EAF5),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'YOUR PROGRESS',
                          style: TextStyle(
                            fontSize: 12,
                            letterSpacing: 1.5,
                            color: Colors.blueGrey,
                          ),
                        ),

                        const SizedBox(height: 12),

                        Text(
                          'Level $_highestUnlockedLevel',
                          style: const TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF253455),
                          ),
                        ),

                        Text(
                          '${_highestUnlockedLevel - 1}'
                          ' levels completed',
                        ),

                        const SizedBox(height: 8),

                        Text(
                          'Difficulty: $difficulty',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ],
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
