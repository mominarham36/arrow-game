import 'package:flutter/material.dart';
import '../services/settings_controller.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final settings = SettingsController.instance;

  bool _saving = false;

  Future<void> _update(Future<void> Function() action) async {
    if (_saving) return;

    setState(() => _saving = true);

    try {
      await action();
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Unable to save settings')));
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = ArrowFlowPalette.of(context);
    return ListenableBuilder(
      listenable: settings,
      builder: (context, child) {
        return Scaffold(
          appBar: AppBar(title: const Text('Settings')),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            children: [
              Text(
                'PERSONALIZE YOUR PUZZLE',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: palette.mutedInk,
                  letterSpacing: 1.4,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Column(
                  children: [
                    SwitchListTile(
                      secondary: Icon(
                        Icons.volume_up,
                        color: palette.arrowBlue,
                      ),
                      title: const Text('Sound Effects'),
                      subtitle: const Text('Game audio'),
                      value: settings.soundEnabled,
                      onChanged: _saving
                          ? null
                          : (value) => _update(() => settings.setSound(value)),
                    ),
                    const Divider(),
                    SwitchListTile(
                      secondary: Icon(
                        Icons.vibration,
                        color: palette.turnArrow,
                      ),
                      title: const Text('Vibration'),
                      subtitle: const Text('Haptic feedback'),
                      value: settings.vibrationEnabled,
                      onChanged: _saving
                          ? null
                          : (value) =>
                                _update(() => settings.setVibration(value)),
                    ),
                    const Divider(),
                    SwitchListTile(
                      secondary: Icon(Icons.dark_mode, color: palette.ink),
                      title: const Text('Dark Mode'),
                      subtitle: const Text('Change appearance'),
                      value: settings.darkMode,
                      onChanged: _saving
                          ? null
                          : (value) =>
                                _update(() => settings.setDarkMode(value)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              Center(
                child: Text(
                  'Arrow Flow  •  Calm puzzles, clear thinking',
                  style: TextStyle(color: palette.mutedInk),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
