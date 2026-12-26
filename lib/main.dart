import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'services/settings_controller.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await SettingsController.instance.load();
  } catch (e) {
    debugPrint('Unable to load settings: $e');
  }

  runApp(const ArrowFlowApp());
}

class ArrowFlowApp extends StatelessWidget {
  const ArrowFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = SettingsController.instance;

    return ListenableBuilder(
      listenable: settings,
      builder: (context, child) {
        return MaterialApp(
          title: 'Arrow Flow',
          debugShowCheckedModeBanner: false,

          theme: ArrowFlowTheme.light(),
          darkTheme: ArrowFlowTheme.dark(),

          themeMode: settings.themeMode,

          home: const HomeScreen(),
        );
      },
    );
  }
}
