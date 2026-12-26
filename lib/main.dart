import 'package:flutter/material.dart';

import 'screens/home_screen.dart';

void main() {
  runApp(const ArrowFlowApp());
}

class ArrowFlowApp extends StatelessWidget {
  const ArrowFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Arrow Flow',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF3978D5),
      ),
      home: const HomeScreen(),
    );
  }
}
