import 'package:flutter/material.dart';
import 'package:wifite/Home/Home.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Deshabilita algunas animaciones debug
  WidgetsFlutterBinding.ensureInitialized();

  debugPrintRebuildDirtyWidgets = false;
  debugPrintScheduleBuildForStacks = false;

  runApp(const Wifite());
}

class Wifite extends StatelessWidget {
  const Wifite({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Wifite',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const Home(),
    );
  }
}
