// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../features/dashboard/dashboard_screen.dart';
import '../../features/products/products_screen.dart';
import 'app_bottom_bar.dart';

/// Main application shell managing bottom navigation tabs.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F8),
      body: IndexedStack(
        index: _currentIndex,
        children: const [
          DashboardScreen(),
          Center(child: Text('Sales Order')),
          ProductsScreen(),
          Center(child: Text('Profile')),
        ],
      ),
      bottomNavigationBar: AppBottomBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
      ),
    );
  }
}
