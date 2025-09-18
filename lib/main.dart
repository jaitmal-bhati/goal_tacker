import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:true_habit/provider/goal_provider.dart';
import 'package:true_habit/provider/revision_provider.dart';
import 'package:true_habit/provider/theme_provider.dart';
//import 'package:true_habit/provider/timer_provider.dart';
import 'package:true_habit/themes/app_theme.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:true_habit/widgets/home_screen.dart';

enum GoalPriority { low, medium, high }

extension DateTimeExtension on DateTime {
  String toShortDateString() {
    return '$day/${month.toString().padLeft(2, '0')}/$year';
  }
}

extension StringExtension on String {
  String capitalize() {
    if (isEmpty) return '';
    return '${this[0].toUpperCase()}${substring(1)}';
  }
}

// --- Main App Entry Point ---
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  final goalsBox = await Hive.openBox<String>('goalsBox');
  final revisionBox = await Hive.openBox<String>('revisionBox');

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => RevisionProvider(revisionBox)),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),

        ChangeNotifierProvider(create: (context) {
          final revisionProvider = Provider.of<RevisionProvider>(context, listen: false);
          return GoalProvider(goalsBox, revisionProvider);
        }),

      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return MaterialApp(
      title: 'True Habit',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeProvider.themeMode,
      // ✅ use provider
      home: HomeScreen(),
    );
  }
}
