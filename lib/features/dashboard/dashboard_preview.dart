// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../core/navigation/app_bottom_bar.dart';
import 'dashboard_screen.dart';

void main() {
  runApp(const DashboardPreviewApp());
}

/// Standalone preview app for [DashboardScreen] and [AppBottomBar].
class DashboardPreviewApp extends StatelessWidget {
  const DashboardPreviewApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Dashboard Preview',
      theme: ThemeData.light(),
      home: const PreviewShell(),
    );
  }
}

/// Temporary shell widget for previewing bottom bar navigation.
class PreviewShell extends StatefulWidget {
  const PreviewShell({super.key});

  @override
  State<PreviewShell> createState() => _PreviewShellState();
}

class _PreviewShellState extends State<PreviewShell> {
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
          Center(child: Text('Product')),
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
