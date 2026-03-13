
import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'screens/checkin_screen.dart';
import 'screens/finish_class_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Class Check-in',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const HomeScreen(),
      routes: {
        '/checkin': (context) => CheckinScreen(),
        '/finish': (context) => FinishClassScreen(),
      },
    );
  }
}


