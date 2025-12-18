import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tuklasanon2d/screens/game_screen.dart';

void main() {
  // Set the entire app to landscape orientation permanently
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  runApp(const TuklasanonApp());
}

class TuklasanonApp extends StatelessWidget {
  const TuklasanonApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TUKLASANON – Panaw sa Kahibalo',
      theme: ThemeData(primarySwatch: Colors.deepPurple),
      home: const GameScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
