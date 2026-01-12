import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'features/dashboard/dashboard_page.dart';

class TelorPemecahApp extends StatelessWidget {
  const TelorPemecahApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Telor Pemecah',
      theme: AppTheme.lightTheme,
      debugShowCheckedModeBanner: false,
      home: const DashboardPage(),
    );
  }
}
