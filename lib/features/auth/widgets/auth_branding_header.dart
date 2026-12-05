import 'package:material_ui/material_ui.dart';

/// Official Aura Luxe brand logo asset path.
const String auraLuxeLogoAsset = 'assets/images/aura_luxe_logo.png';

/// Aura Luxe brand header displayed at the top of the Login Screen.
class AuthBrandingHeader extends StatelessWidget {
  const AuthBrandingHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 160, maxHeight: 88),
          child: Image.asset(
            auraLuxeLogoAsset,
            key: const Key('aura_luxe_login_logo'),
            fit: BoxFit.contain,
            semanticLabel: 'Aura Luxe logo',
          ),
        ),
        const SizedBox(height: 10),
      ],
    );
  }
}
