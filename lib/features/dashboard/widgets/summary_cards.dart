import 'package:material_ui/material_ui.dart';

import '../models/dashboard_models.dart';

/// 2x2 grid of live KPI summary cards for the dashboard.
class SummaryCards extends StatelessWidget {
  const SummaryCards({
    super.key,
    required this.data,
  });

  final DashboardData data;

  static const Color _darkText = Color(0xFF202B36);
  static const Color _mutedText = Color(0xFF66737D);
  static const Color _gold = Color(0xFFC68A4D);
  static const Color _goldTint = Color(0xFFFAF1E6);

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
      ),
      _SummaryCardItem(
        label: 'Win Rate',
        value: '${_formatWinRate(data.winRate)}%',
        icon: Icons.trending_up_rounded,
      ),
      _SummaryCardItem(
        label: 'To Invoice',
        value: data.toInvoiceCount.toString(),
        icon: Icons.receipt_long_outlined,
      ),
      _SummaryCardItem(
        label: 'Open Quotations',
        value: data.quotationsCount.toString(),
        icon: Icons.description_outlined,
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
  });

  final String label;
  final String value;
  final IconData icon;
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
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFF0ECE6)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 10,
            offset: Offset(0, 3),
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
            decoration: const BoxDecoration(
              color: SummaryCards._goldTint,
              shape: BoxShape.circle,
            ),
            child: Icon(
              item.icon,
              color: SummaryCards._gold,
              size: 19,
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
                  fontSize: 12.5,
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
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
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
