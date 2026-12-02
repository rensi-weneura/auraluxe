import 'package:material_ui/material_ui.dart';

/// Shared design tokens for the Aura Luxe authentication feature.
class AuthTheme {
  AuthTheme._();

  static const Color primaryTeal = Color(0xFF087F8C);
  static const Color backgroundSoft = Color(0xFFF5F7F8);
  static const Color cardWhite = Color(0xFFFFFFFF);
  static const Color textDark = Color(0xFF202B36);
  static const Color textMuted = Color(0xFF5D6B78);
  static const Color borderSubtle = Color(0xFFDCE2E6);
  static const Color errorRed = Color(0xFFC62828);
  static const Color errorSurface = Color(0xFFFDECEC);

  static const double cardRadius = 16.0;
  static const double fieldRadius = 12.0;
  static const double buttonRadius = 12.0;

  static InputDecoration inputDecoration({
    required String labelText,
    String? hintText,
    IconData? prefixIcon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: labelText,
      hintText: hintText,
      labelStyle: const TextStyle(
        color: textMuted,
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
      hintStyle: TextStyle(
        color: textMuted.withValues(alpha: 0.7),
        fontSize: 14,
      ),
      prefixIcon: prefixIcon != null
          ? Icon(prefixIcon, color: textMuted, size: 20)
          : null,
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: backgroundSoft,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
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
