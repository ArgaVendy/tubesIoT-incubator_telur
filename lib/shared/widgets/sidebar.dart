import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/menu_type.dart';
import '../../core/services/navigation_service.dart';

class Sidebar extends StatelessWidget {
  const Sidebar({super.key});

  @override
  Widget build(BuildContext context) {
    final nav = context.watch<NavigationService>();

    return Container(
      width: 220,
      color: const Color(0xFF2F4F2F),
      child: Column(
        children: [
          const SizedBox(height: 40),
          const Text(
            'TELOR\nPEMECAH',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white, fontSize: 18),
          ),
          const SizedBox(height: 40),

          _MenuItem(
            title: 'Dashboard',
            active: nav.currentMenu == MenuType.dashboard,
            onTap: () => nav.changeMenu(MenuType.dashboard),
          ),
          _MenuItem(
            title: 'Monitoring',
            active: nav.currentMenu == MenuType.monitoring,
            onTap: () => nav.changeMenu(MenuType.monitoring),
          ),
          _MenuItem(
            title: 'Report',
            active: nav.currentMenu == MenuType.report,
            onTap: () => nav.changeMenu(MenuType.report),
          ),
          _MenuItem(
            title: 'Controlling',
            active: nav.currentMenu == MenuType.controlling,
            onTap: () => nav.changeMenu(MenuType.controlling),
          ),
        ],
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  final String title;
  final bool active;
  final VoidCallback onTap;

  const _MenuItem({
    required this.title,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
        color: active ? Colors.white24 : Colors.transparent,
        child: Text(title, style: const TextStyle(color: Colors.white)),
      ),
    );
  }
}
