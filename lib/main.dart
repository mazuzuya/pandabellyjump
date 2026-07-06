import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'game/ui/game_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);
  runApp(const PandaBellyApp());
}

class PandaBellyApp extends StatelessWidget {
  const PandaBellyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Panda Belly',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0D241F)),
        useMaterial3: true,
      ),
      home: const GameScreen(),
    );
  }
}
