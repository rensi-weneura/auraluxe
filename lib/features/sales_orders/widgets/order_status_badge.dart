import 'package:material_ui/material_ui.dart';

import '../models/sales_order_models.dart';
import '../theme/sales_order_theme.dart';

/// Pill-shaped status badge for a [SalesOrderStatus].
class OrderStatusBadge extends StatelessWidget {
  const OrderStatusBadge({
    super.key,
    required this.status,
    this.labelOverride,
  });

  final SalesOrderStatus status;
  final String? labelOverride;

  @override
  Widget build(BuildContext context) {
    final (Color backgroundColor, Color foregroundColor) = switch (status) {
      SalesOrderStatus.confirmed => (
          SalesOrderTheme.primaryTealTint,
          SalesOrderTheme.primaryTeal,
        ),
      SalesOrderStatus.cancelled => (
          SalesOrderTheme.errorSurface,
          SalesOrderTheme.errorRed,
        ),
      SalesOrderStatus.sent => (
          const Color(0xFFEAF2FA),
          const Color(0xFF1F5D99),
        ),
      SalesOrderStatus.draft => (
          SalesOrderTheme.draftBadgeSurface,
          SalesOrderTheme.draftBadgeText,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(SalesOrderTheme.pillRadius),
        border: Border.all(
          color: foregroundColor.withValues(alpha: 0.22),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: foregroundColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            (labelOverride != null && labelOverride!.isNotEmpty)
                ? labelOverride!
                : status.label,
            style: TextStyle(
              color: foregroundColor,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
