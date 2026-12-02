import 'package:material_ui/material_ui.dart';

import '../models/dashboard_models.dart';

/// 2x2 grid of live KPI summary cards for the dashboard.
class SummaryCards extends StatelessWidget {
  const SummaryCards({
    super.key,
    required this.data,
  });

  final DashboardData data;

  static const Color _darkText = Color(0xFF334155);
  static const Color _mutedText = Color(0xFF64748B);
  static const Color _teal = Color(0xFF087F8C);
  static const Color _lightTeal = Color(0xFFE6F4F5);

  @override
  Widget build(BuildContext context) {
    final items = [
      _SummaryCardItem(
        label: 'Total Sales',
        value: _formatCurrency(
          data.salesOrdersAmount.round(),
          data.currencySymbol,
        ),
        icon: Icons.bar_chart_rounded,
        iconColor: _teal,
        iconBackground: _lightTeal,
      ),
      _SummaryCardItem(
        label: 'Win Rate',
        value: '${_formatWinRate(data.winRate)}%',
        icon: Icons.trending_up_rounded,
        iconColor: _teal,
        iconBackground: _lightTeal,
      ),
      _SummaryCardItem(
        label: 'To Invoice',
        value: data.toInvoiceCount.toString(),
        icon: Icons.receipt_long_outlined,
        iconColor: const Color(0xFFD9822B),
        iconBackground: const Color(0xFFFDF3E7),
      ),
      _SummaryCardItem(
        label: 'Open Quotations',
        value: data.quotationsCount.toString(),
        icon: Icons.description_outlined,
        iconColor: const Color(0xFF4A6580),
        iconBackground: const Color(0xFFEDF1F7),
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 12.0;
        final cardWidth = (constraints.maxWidth - spacing) / 2;
        const targetCardHeight = 124.0;
        final aspectRatio = (cardWidth / targetCardHeight).clamp(1.0, 2.2);

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: items.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: spacing,
            mainAxisSpacing: spacing,
            childAspectRatio: aspectRatio,
          ),
          itemBuilder: (context, index) => _SummaryCard(item: items[index]),
        );
      },
    );
  }

  static String _formatWinRate(double winRate) {
    return winRate == winRate.roundToDouble()
        ? winRate.toInt().toString()
        : winRate.toStringAsFixed(1);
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

class _SummaryCardItem {
  const _SummaryCardItem({
    required this.label,
    required this.value,
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color iconColor;
  final Color iconBackground;
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.item});

  final _SummaryCardItem item;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: item.iconBackground,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              item.icon,
              color: item.iconColor,
              size: 20,
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: SummaryCards._mutedText,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                item.value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w600,
                  color: SummaryCards._darkText,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
