import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:quickscan/screens/main_navigation_screen.dart';
import 'services/hive_service.dart';
import 'utils/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  await HiveService.init();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'QuickScan',
      theme: AppTheme.lightTheme,

      home: const MainNavScreen(),

    );
  }
}