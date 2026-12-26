import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class GameResultScreen extends StatelessWidget {
  final bool won;
  final int levelNumber;
  final int lives;
  final int totalArrows;
  final int remainingArrows;
  final bool isSaving;
  final String message;

  final VoidCallback onNextLevel;
  final VoidCallback onRetry;
  final VoidCallback onBack;

  const GameResultScreen({
    super.key,
    required this.won,
    required this.levelNumber,
    required this.lives,
    required this.totalArrows,
    required this.remainingArrows,
    required this.isSaving,
    required this.message,
    required this.onNextLevel,
    required this.onRetry,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final palette = ArrowFlowPalette.of(context);
    final clearedArrows = totalArrows - remainingArrows;

    final accentColor = won ? palette.success : palette.danger;

    return Scaffold(
      backgroundColor: palette.canvas,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                children: [
                  // Result icon
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      color: accentColor.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      won
                          ? Icons.emoji_events_rounded
                          : Icons.heart_broken_rounded,
                      size: 70,
                      color: accentColor,
                    ),
                  ),

                  const SizedBox(height: 24),

                  Text(
                    won ? 'Level Complete!' : 'Out of Lives',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 8),

                  Text(
                    'Level $levelNumber',
                    style: TextStyle(fontSize: 18, color: palette.mutedInk),
                  ),

                  const SizedBox(height: 24),

                  // Remaining lives
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      3,
                      (index) => Padding(
                        padding: const EdgeInsets.all(5),
                        child: Icon(
                          index < lives
                              ? Icons.favorite
                              : Icons.favorite_border,
                          size: 34,
                          color: index < lives
                              ? palette.danger
                              : palette.outline,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Completion statistics
                  SizedBox(
                    width: double.infinity,
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          children: [
                            const Text('Arrows Cleared'),

                            const SizedBox(height: 10),

                            Text(
                              '$clearedArrows / $totalArrows',
                              style: TextStyle(
                                fontSize: 30,
                                fontWeight: FontWeight.bold,
                                color: accentColor,
                              ),
                            ),

                            const SizedBox(height: 14),

                            LinearProgressIndicator(
                              value: totalArrows == 0
                                  ? 0.0
                                  : clearedArrows / totalArrows,
                              minHeight: 8,
                              borderRadius: BorderRadius.circular(10),
                              color: accentColor,
                              backgroundColor: palette.outline,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 28),

                  if (isSaving)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 16),
                      child: Text('Saving progress...'),
                    ),

                  if (message.startsWith('Unable'))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Text(
                        message,
                        style: TextStyle(color: palette.danger),
                      ),
                    ),

                  // Primary action
                  SizedBox(
                    width: double.infinity,
                    height: 58,
                    child: FilledButton.icon(
                      onPressed: isSaving
                          ? null
                          : won
                          ? onNextLevel
                          : onRetry,
                      icon: Icon(won ? Icons.arrow_forward : Icons.refresh),
                      label: Text(won ? 'Next Level' : 'Try Again'),
                    ),
                  ),

                  const SizedBox(height: 12),

                  TextButton.icon(
                    onPressed: isSaving ? null : onBack,
                    icon: const Icon(Icons.arrow_back),
                    label: const Text('Back'),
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
