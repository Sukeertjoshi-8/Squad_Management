import 'package:flutter/material.dart';
import 'screens/dashboard.dart';

void main() {
  runApp(const SquadApp());
}

class SquadApp extends StatelessWidget {
  const SquadApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Squad Management',
      debugShowCheckedModeBanner: false, // Removes the 'Debug' banner
      home: const DashboardScreen(),
    );
  }
}
