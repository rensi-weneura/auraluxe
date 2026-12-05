import 'package:material_ui/material_ui.dart';

import '../theme/profile_theme.dart';

/// White rounded section card used across the Profile screen.
class ProfileSectionCard extends StatelessWidget {
  const ProfileSectionCard({
    super.key,
    required this.title,
    required this.children,
  });

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: ProfileTheme.cardWhite,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(ProfileTheme.cardRadius),
        side: const BorderSide(color: ProfileTheme.borderSubtle),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: ProfileTheme.textDark,
                fontSize: 15.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }
}

/// Key-value detail row with graceful placeholder styling for unavailable fields.
class ProfileDetailRow extends StatelessWidget {
  const ProfileDetailRow({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.placeholder = 'Not provided',
  });

  final IconData icon;
  final String label;
  final String value;
  final String placeholder;

  @override
  Widget build(BuildContext context) {
    final bool hasValue = value.trim().isNotEmpty;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(
              icon,
              size: 18,
              color: ProfileTheme.textMuted,
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 112,
            child: Text(
              label,
              style: const TextStyle(
                color: ProfileTheme.textMuted,
                fontSize: 13.5,
              ),
            ),
          ),
          Expanded(
            child: Text(
              hasValue ? value : placeholder,
              textAlign: TextAlign.end,
              style: TextStyle(
                color: hasValue ? ProfileTheme.textDark : ProfileTheme.textMuted,
                fontSize: 13.5,
                fontWeight: hasValue ? FontWeight.w600 : FontWeight.w400,
                fontStyle: hasValue ? FontStyle.normal : FontStyle.italic,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
