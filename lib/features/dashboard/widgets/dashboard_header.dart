import 'package:material_ui/material_ui.dart';

/// Top header and greeting section for the dashboard screen.
class DashboardHeader extends StatelessWidget {
  const DashboardHeader({
    super.key,
    this.userName,
    this.companyName,
  });

  final String? userName;
  final String? companyName;

  static const Color _darkText = Color(0xFF334155);
  static const Color _mutedText = Color(0xFF64748B);

  @override
  Widget build(BuildContext context) {
    final displayName = (userName != null && userName!.trim().isNotEmpty)
        ? userName!.trim()
        : 'Rensi';
    final subtitle = (companyName != null && companyName!.trim().isNotEmpty)
        ? companyName!.trim()
        : 'ERP';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Image.asset(
              'assets/images/aura_company_logo.png',
              width: 44,
              height: 40,
              fit: BoxFit.contain,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Aura Luxe',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: _darkText,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 1.1,
                      color: _mutedText,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Text(
          'Good morning, $displayName',
          style: const TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.w600,
            color: _darkText,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          "Here's your business overview",
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: _mutedText,
          ),
        ),
      ],
    );
  }
}
