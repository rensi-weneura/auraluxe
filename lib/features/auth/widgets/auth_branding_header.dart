import 'package:material_ui/material_ui.dart';

import '../theme/auth_theme.dart';

/// Official Aura Luxe brand logo asset path.
const String auraLuxeLogoAsset = 'assets/images/aura_luxe_logo.png';

/// Aura Luxe brand header displayed at the top of the Login Screen.
class AuthBrandingHeader extends StatelessWidget {
  const AuthBrandingHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          decoration: BoxDecoration(
            color: AuthTheme.cardWhite,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AuthTheme.borderSubtle),
            boxShadow: [
              BoxShadow(
                color: AuthTheme.textDark.withValues(alpha: 0.05),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 160,
              maxHeight: 78,
            ),
            child: Image.asset(
              auraLuxeLogoAsset,
              key: const Key('aura_luxe_login_logo'),
              fit: BoxFit.contain,
              semanticLabel: 'Aura Luxe logo',
            ),
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'Aura Luxe',
          style: TextStyle(
            color: AuthTheme.textDark,
            fontSize: 20,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.3,
          ),
        ),
        const SizedBox(height: 2),
        const Text(
          'Odoo ERP Mobile Workspace',
          style: TextStyle(
            color: AuthTheme.textMuted,
            fontSize: 13.5,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }
}
