import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:material_ui/material_ui.dart';

/// Curved bottom navigation bar powered by `curved_navigation_bar`.
class AppBottomBar extends StatelessWidget {
  const AppBottomBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.showDashboard = true,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final bool showDashboard;

  static const Color _selectedColor = Color(0xFFD08842);
  static const Color _unselectedColor = Color(0xFF202B36);
  static const Color _barColor = Color(0xFFFAF1E6);
  static const Color _pageBackground = Color(0xFFFAF8F5);

  static const List<IconData> _allIcons = <IconData>[
    Icons.grid_view_rounded,
    Icons.receipt_long_rounded,
    Icons.inventory_2_rounded,
    Icons.person_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    final List<IconData> icons = showDashboard
        ? _allIcons
        : _allIcons.sublist(1);
    final int safeIndex = currentIndex.clamp(0, icons.length - 1);

    return SafeArea(
      top: false,
      child: CurvedNavigationBar(
        key: ValueKey<bool>(showDashboard),
        index: safeIndex,
        height: 60,
        color: _barColor,
        buttonBackgroundColor: _selectedColor,
        backgroundColor: _pageBackground,
        animationCurve: Curves.easeInOut,
        animationDuration: const Duration(milliseconds: 300),
        onTap: onTap,
        items: List<Widget>.generate(icons.length, (int i) {
          final bool isSelected = i == safeIndex;
          return Icon(
            icons[i],
            size: 26,
            color: isSelected ? Colors.white : _unselectedColor,
          );
        }),
      ),
    );
  }
}
