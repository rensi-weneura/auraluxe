import 'package:material_ui/material_ui.dart';

/// Top header and greeting section for the dashboard screen.
class DashboardHeader extends StatelessWidget {
  const DashboardHeader({
    super.key,
    this.userName,
    this.companyName,
    this.onRefresh,
    this.onLogout,
  });

  final String? userName;
  final String? companyName;
  final VoidCallback? onRefresh;
  final VoidCallback? onLogout;

  static const Color _darkText = Color(0xFF202B36);
  static const Color _mutedText = Color(0xFF66737D);

  @override
  Widget build(BuildContext context) {
    final displayName = (userName != null && userName!.trim().isNotEmpty)
        ? userName!.trim()
        : 'Rensi';
    final subtitle = (companyName != null && companyName!.trim().isNotEmpty)
        ? companyName!.trim()
        : 'My Company';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Image.asset(
              'assets/images/aura_company_logo.png',
              width: 44,
              height: 42,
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
                      fontWeight: FontWeight.w700,
                      color: _darkText,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: _mutedText,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Text(
          'Good morning, $displayName',
          style: const TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w700,
            color: _darkText,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          "Here's your business overview",
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w400,
            color: _mutedText,
          ),
        ),
      ],
    );
  }
}
