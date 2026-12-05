import 'package:material_ui/material_ui.dart';

/// Shared design tokens and formatting helpers for the Sales Orders module.
class SalesOrderTheme {
  SalesOrderTheme._();

  static const Color primaryTeal = Color(0xFFC68A4D);
  static const Color primaryTealTint = Color(0xFFFAF1E6);
  static const Color backgroundSoft = Color(0xFFFAF8F5);
  static const Color cardWhite = Color(0xFFFFFFFF);
  static const Color textDark = Color(0xFF202B36);
  static const Color textMuted = Color(0xFF66737D);
  static const Color borderSubtle = Color(0xFFF0ECE6);
  static const Color draftBadgeSurface = Color(0xFFF3EFEA);
  static const Color draftBadgeText = Color(0xFF455463);
  static const Color errorRed = Color(0xFFC62828);
  static const Color errorSurface = Color(0xFFFDECEC);

  static const double cardRadius = 16.0;
  static const double fieldRadius = 12.0;
  static const double pillRadius = 999.0;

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
      suffixIcon: suffixIcon,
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

/// Lightweight currency and date formatters without external dependencies.
class SalesOrderFormatters {
  SalesOrderFormatters._();

  static const List<String> _months = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static String formatCurrency(double amount, {String symbol = '₹'}) {
    final bool isNegative = amount < 0;
    final double absValue = amount.abs();
    final List<String> parts = absValue.toStringAsFixed(2).split('.');
    final String integerPart = parts[0];
    final String decimalPart = parts[1];

    final StringBuffer buffer = StringBuffer();
    for (int i = 0; i < integerPart.length; i++) {
      final int remaining = integerPart.length - i;
      buffer.write(integerPart[i]);
      if (remaining > 1 && remaining % 3 == 1) {
        buffer.write(',');
      }
    }

    return '${isNegative ? '-' : ''}$symbol${buffer.toString()}.$decimalPart';
  }

  static String formatDate(DateTime date) {
    final String month = _months[date.month - 1];
    return '$month ${date.day}, ${date.year}';
  }

  static String formatOdooDateTime(DateTime date) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${date.year}-${two(date.month)}-${two(date.day)} '
        '${two(date.hour)}:${two(date.minute)}:${two(date.second)}';
  }
}
