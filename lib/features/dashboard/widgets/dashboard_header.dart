import 'package:material_ui/material_ui.dart';

/// Top header and greeting section for the dashboard screen.
class DashboardHeader extends StatelessWidget {
  const DashboardHeader({super.key});

  static const Color _darkText = Color(0xFF202B36);
  static const Color _mutedText = Color(0xFF64748B);
  static const Color _teal = Color(0xFF087F8C);
  static const Color _lightTeal = Color(0xFFE6F4F5);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(
              Icons.spa_outlined,
              color: _teal,
              size: 28,
            ),
            const SizedBox(width: 10),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Aura Luxe',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: _darkText,
                    height: 1.1,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'ERP',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 1.2,
                    color: _mutedText,
                  ),
                ),
              ],
            ),
            const Spacer(),
            Stack(
              clipBehavior: Clip.none,
              children: [
                IconButton(
                  onPressed: () {},
                  icon: const Icon(
                    Icons.notifications_none_rounded,
                    color: _darkText,
                    size: 24,
                  ),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 36,
                    minHeight: 36,
                  ),
                ),
                Positioned(
                  right: 7,
                  top: 7,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: _teal,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 8),
            Container(
              width: 36,
              height: 36,
              decoration: const BoxDecoration(
                color: _lightTeal,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.person_rounded,
                color: _teal,
                size: 20,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        const Text(
          'Good morning, Rensi',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: _darkText,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          "Here's your business overview",
          style: TextStyle(
            fontSize: 14,
            color: _mutedText,
          ),
        ),
      ],
    );
  }
}
