// ignore: deprecated_member_use
import 'package:flutter/material.dart' as legacy_material
    show DefaultMaterialLocalizations;
import 'package:material_ui/material_ui.dart';
import 'package:stylish_bottom_bar/stylish_bottom_bar.dart';

/// Reusable bottom navigation bar powered by `stylish_bottom_bar`.
class AppBottomBar extends StatelessWidget {
  const AppBottomBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  static const Color _selectedColor = Color(0xFF087F8C);
  static const Color _unselectedColor = Color(0xFF64748B);

  @override
  Widget build(BuildContext context) {
    return Localizations.override(
      context: context,
      delegates: const [
        legacy_material.DefaultMaterialLocalizations.delegate,
      ],
      child: StylishBottomBar(
        backgroundColor: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        elevation: 8,
        currentIndex: currentIndex,
        onTap: onTap,
        option: BubbleBarOptions(
          barStyle: BubbleBarStyle.horizontal,
          bubbleFillStyle: BubbleFillStyle.fill,
          opacity: 0.2,
        ),
        items: [
          BottomBarItem(
            icon: const Icon(Icons.grid_view_outlined),
            selectedIcon: const Icon(Icons.grid_view_rounded),
            backgroundColor: _selectedColor,
            selectedColor: _selectedColor,
            unSelectedColor: _unselectedColor,
            title: const Text('Dashboard'),
          ),
          BottomBarItem(
            icon: const Icon(Icons.receipt_long_outlined),
            selectedIcon: const Icon(Icons.receipt_long_rounded),
            backgroundColor: _selectedColor,
            selectedColor: _selectedColor,
            unSelectedColor: _unselectedColor,
            title: const Text('Sales Order'),
          ),
          BottomBarItem(
            icon: const Icon(Icons.inventory_2_outlined),
            selectedIcon: const Icon(Icons.inventory_2_rounded),
            backgroundColor: _selectedColor,
            selectedColor: _selectedColor,
            unSelectedColor: _unselectedColor,
            title: const Text('Product'),
          ),
          BottomBarItem(
            icon: const Icon(Icons.person_outline_rounded),
            selectedIcon: const Icon(Icons.person_rounded),
            backgroundColor: _selectedColor,
            selectedColor: _selectedColor,
            unSelectedColor: _unselectedColor,
            title: const Text('Profile'),
          ),
        ],
      ),
    );
  }
}
