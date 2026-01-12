import 'package:flutter/material.dart';
import '../constants/menu_type.dart';

class NavigationService extends ChangeNotifier {
  MenuType _currentMenu = MenuType.dashboard;

  MenuType get currentMenu => _currentMenu;

  void changeMenu(MenuType menu) {
    _currentMenu = menu;
    notifyListeners();
  }
}
