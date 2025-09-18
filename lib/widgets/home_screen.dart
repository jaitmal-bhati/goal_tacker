import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:true_habit/widgets/view/revisionView.dart';
//import 'package:true_habit/widgets/view/revisionView.dart';
//import 'package:true_habit/widgets/view/timerView.dart';

import '../provider/theme_provider.dart';
import 'view/GoalListView.dart';
import 'add_goal_dailog.dart';
import 'view/analyticsView.dart';
import 'data_management_dailog.dart';
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  _HomeScreenState createState() => _HomeScreenState();
}
class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late TabController _tabController;
  late AnimationController _fabController;
  late Animation<double> _fabAnimation;
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _fabController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _fabAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _fabController, curve: Curves.easeInOut));
    _tabController.addListener(() {
      if (mounted) {
        setState(() {
          if (_tabController.index == 0) {
            _fabController.forward();
          } else {
            _fabController.reverse();
          }
        });
      }
    });
    // Show FAB initially since we start on Goals tab
    _fabController.forward();
  }
  @override
  void dispose() {
    _tabController.dispose();
    _fabController.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Goal Tracker', style: theme.appBarTheme.titleTextStyle),
        backgroundColor: theme.appBarTheme.backgroundColor,
        foregroundColor: theme.appBarTheme.foregroundColor,
        elevation: 0,
        actions: [
          // Data Management Button
          IconButton(
            icon: const Icon(Icons.cloud_sync),
            onPressed: () {
              showDialog(
                context: context,
                barrierDismissible: true,
                builder: (BuildContext context) {
                  return const DataManagementDialog();
                },
              );
            },
            tooltip: 'Data Management',
          ),
          // Theme Toggle Button
          Consumer<ThemeProvider>(
            builder: (context, themeProvider, _) {
              return IconButton(
                iconSize: 30,
                icon: Icon(
                  themeProvider.themeMode == ThemeMode.dark
                      ? Icons.light_mode
                      : Icons.dark_mode,
                ),
                onPressed: () {
                  themeProvider.toggleTheme(
                    themeProvider.themeMode != ThemeMode.dark,
                  );
                },
                tooltip: 'Toggle Theme',
              );
            },
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(90),
          child: Container(
            decoration: BoxDecoration(
              color: theme.appBarTheme.backgroundColor,
            ),
            child: TabBar(
              controller: _tabController,
              tabs: const [
                Tab(icon: Icon(Icons.topic_outlined), text: 'Goals'),
               // Tab(icon: Icon(Icons.timer_outlined), text: 'Timer'),
                Tab(icon: Icon(Icons.event_repeat_rounded), text: 'Revision'),
                Tab(icon: Icon(Icons.analytics_outlined), text: 'Analytics'),
              ],
              indicatorColor: theme.appBarTheme.foregroundColor,
              indicatorWeight: 3,
              indicatorSize: TabBarIndicatorSize.label,
              labelColor: theme.appBarTheme.foregroundColor,
              unselectedLabelColor: theme.appBarTheme.foregroundColor
                  ?.withOpacity(0.5),
              labelStyle: TextStyle(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
              unselectedLabelStyle: const TextStyle(
                fontWeight: FontWeight.normal,
                fontSize: 14,
              ),
            ),
          ),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(color: theme.colorScheme.surface),
        child: TabBarView(
          controller: _tabController,
          children: const [
            GoalListView(),
            //TimerView(),
            RevisionView(),
            AnalyticsView()],
        ),
      ),
      floatingActionButton: ScaleTransition(
        scale: _fabAnimation,
        child: FloatingActionButton.extended(
          onPressed:
              () => showDialog(
                context: context,
                barrierDismissible: false,
                builder: (BuildContext context) {
                  return const AddGoalDialog();
                },
              ),
          backgroundColor: theme.floatingActionButtonTheme.backgroundColor,
          foregroundColor: theme.floatingActionButtonTheme.foregroundColor,
          elevation: 8,
          icon: const Icon(Icons.add_rounded),
          label: const Text(
            'New Goal',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }
}
