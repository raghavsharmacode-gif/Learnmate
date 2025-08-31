import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'package:firebase_core/firebase_core.dart';
// If using Firestore right away:
// import 'package:cloud_firestore/cloud_firestore.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const LearnmateApp());
  await Firebase.initializeApp();
  runApp(const LearnmateApp());
}

class LearnmateApp extends StatelessWidget {
  const LearnmateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Learnmate',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.light, // Force light mode
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFFE53935), // nice red accent
        brightness: Brightness.light,
      ),
      home: const HomeScreen(),
    );
  }
}
