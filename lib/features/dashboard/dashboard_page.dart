import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/menu_type.dart';
import '../../core/services/navigation_service.dart';
import '../../core/services/user_service.dart';
import '../../core/services/user_role.dart';

import '../monitoring/monitoring_page.dart';
import '../report/report_page.dart';
import '../controlling/controlling_page.dart';

import '../../shared/widgets/sidebar.dart';
import '../../shared/widgets/dashboard_cards.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  /// Menentukan konten berdasarkan menu yang dipilih
  Widget _buildContent(MenuType menu) {
    // 🔐 Role-based access control
    if (menu == MenuType.controlling && UserService.role == UserRole.client) {
      return const Center(
        child: Text(
          'Access Denied\n(Admin Only)',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 20),
        ),
      );
    }

    switch (menu) {
      case MenuType.monitoring:
        return const MonitoringPage();
      case MenuType.report:
        return const ReportPage();
      case MenuType.controlling:
        return const ControllingPage();
      case MenuType.dashboard:
      default:
        return const DashboardContent(); // ⬅️ GAS & MQTT ada di sini
    }
  }

  @override
  Widget build(BuildContext context) {
    final menu = context.watch<NavigationService>().currentMenu;

    return Scaffold(
      body: Row(
        children: [
          const Sidebar(),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: _buildContent(menu),
            ),
          ),
        ],
      ),
    );
  }
}
