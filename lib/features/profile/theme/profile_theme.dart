 import 'package:material_ui/material_ui.dart';

/// Shared design tokens for the Aura Luxe Profile module.
class ProfileTheme {
  ProfileTheme._();

  static const Color primaryTeal = Color(0xFFC68A4D);
  static const Color primaryTealTint = Color(0xFFFAF1E6);
  static const Color backgroundSoft = Color(0xFFFAF8F5);
  static const Color cardWhite = Color(0xFFFFFFFF);
  static const Color textDark = Color(0xFF202B36);
  static const Color textMuted = Color(0xFF66737D);
  static const Color borderSubtle = Color(0xFFF0ECE6);
  static const Color errorRed = Color(0xFFC62828);
  static const Color errorSurface = Color(0xFFFDECEC);

  static const double cardRadius = 16.0;
  static const double fieldRadius = 12.0;

  static const String logoAsset = 'assets/images/aura_luxe_logo.png';

  static InputDecoration inputDecoration({
    required String labelText,
    String? hintText,
    IconData? prefixIcon,
  }) {
    return InputDecoration(
      labelText: labelText,
      hintText: hintText,
      labelStyle: const TextStyle(
        color: textMuted,
        fontSize: 13.5,
        fontWeight: FontWeight.w500,
      ),
      hintStyle: TextStyle(
        color: textMuted.withValues(alpha: 0.7),
        fontSize: 14,
      ),
      prefixIcon: prefixIcon != null
          ? Icon(prefixIcon, color: textMuted, size: 20)
          : null,
      filled: true,
      fillColor: backgroundSoft,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(fieldRadius),
        borderSide: const BorderSide(color: borderSubtle),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(fieldRadius),
        borderSide: const BorderSide(color: borderSubtle),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(fieldRadius),
        borderSide: const BorderSide(color: primaryTeal, width: 1.6),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(fieldRadius),
        borderSide: const BorderSide(color: errorRed),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(fieldRadius),
        borderSide: const BorderSide(color: errorRed, width: 1.6),
      ),
      errorMaxLines: 2,
    );
  }
}
