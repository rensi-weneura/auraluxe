import 'package:material_ui/material_ui.dart';

import '../models/dashboard_models.dart';

/// Section displaying recent sales orders as individual cards.
class RecentOrdersList extends StatelessWidget {
  const RecentOrdersList({
    super.key,
    required this.orders,
    this.currencySymbol = '₹',
    this.onViewAll,
  });

  final List<DashboardRecentOrder> orders;
  final String currencySymbol;
  final VoidCallback? onViewAll;

  static const Color _darkText = Color(0xFF202B36);
  static const Color _mutedText = Color(0xFF66737D);
  static const Color _gold = Color(0xFFC68A4D);
  static const Color _goldTint = Color(0xFFFAF1E6);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Recent Orders',
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
                color: _darkText,
              ),
            ),
            InkWell(
              onTap: onViewAll,
              borderRadius: BorderRadius.circular(6),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'View All',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: _gold,
                      ),
                    ),
                    SizedBox(width: 2),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 16,
                      color: _gold,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (orders.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFF0ECE6)),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x08000000),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: const Center(
              child: Text(
                'No recent orders found.',
                style: TextStyle(
                  fontSize: 13,
                  color: _mutedText,
                ),
              ),
            ),
          )
        else
          Column(
            children: List.generate(orders.length, (index) {
              final order = orders[index];
              final isLast = index == orders.length - 1;
              return Padding(
                padding: EdgeInsets.only(bottom: isLast ? 0 : 7),
                child: _RecentOrderCard(
                  order: order,
                  currencySymbol: currencySymbol,
                ),
              );
            }),
          ),
      ],
    );
  }
}

class _RecentOrderCard extends StatelessWidget {
  const _RecentOrderCard({
    required this.order,
    required this.currencySymbol,
  });

  final DashboardRecentOrder order;
  final String currencySymbol;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFF0ECE6)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: RecentOrdersList._goldTint,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.receipt_long_outlined,
              color: RecentOrdersList._gold,
              size: 18,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  order.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: RecentOrdersList._darkText,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  order.partnerName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: RecentOrdersList._mutedText,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _formatCurrency(order.amountTotal.round(), currencySymbol),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: RecentOrdersList._darkText,
                ),
              ),
              const SizedBox(height: 4),
              _StatusBadge(state: order.state),
            ],
          ),
        ],
      ),
    );
  }

  static String _formatCurrency(int amount, String symbol) {
    final digits = amount.toString();
    if (digits.length <= 3) {
      return '$symbol$digits';
    }
    final lastThree = digits.substring(digits.length - 3);
    final rest = digits.substring(0, digits.length - 3);
    final buffer = StringBuffer();
    for (var i = 0; i < rest.length; i++) {
      final remaining = rest.length - i;
      buffer.write(rest[i]);
      if (remaining > 1 && remaining.isOdd) {
        buffer.write(',');
      }
    }
    return '$symbol$buffer,$lastThree';
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.state});

  final String state;

  @override
  Widget build(BuildContext context) {
    final normalized = state.trim().toLowerCase();
    final String label;
    final Color backgroundColor;
    final Color textColor;

    if (normalized == 'sale' || normalized == 'done') {
      label = 'Confirmed';
      backgroundColor = const Color(0xFFE6F7ED);
      textColor = const Color(0xFF15803D);
    } else if (normalized == 'cancel') {
      label = 'Cancelled';
      backgroundColor = const Color(0xFFFEE2E2);
      textColor = const Color(0xFFB91C1C);
    } else {
      label = 'Draft';
      backgroundColor = RecentOrdersList._goldTint;
      textColor = RecentOrdersList._gold;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
    );
  }
}
