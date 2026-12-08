import 'package:material_ui/material_ui.dart';

import '../models/dashboard_models.dart';
import 'glass_card.dart';

/// Horizontal row of 4 square-proportioned KPI summary cards for the dashboard.
class SummaryCards extends StatelessWidget {
  const SummaryCards({
    super.key,
    required this.data,
  });

  final DashboardData data;

  static const Color _darkText = Color(0xFF1C252E);
  static const Color _mutedText = Color(0xFF5D6B78);
  static const Color _sageBg = Color(0xFFEDF2E8);
  static const Color _sageIcon = Color(0xFF566E44);
  static const Color _amberBg = Color(0xFFFDF0DD);
  static const Color _amberIcon = Color(0xFFC98427);

  @override
  Widget build(BuildContext context) {
    final items = <_SummaryCardItem>[
      _SummaryCardItem(
        label: 'Total\nProducts',
        value: data.totalProductsCount.toString(),
        icon: Icons.inventory_2_outlined,
        iconBgColor: _sageBg,
        iconColor: _sageIcon,
        valueColor: _darkText,
      ),
      _SummaryCardItem(
        label: 'Sales\nOrders',
        value: data.salesOrdersCount.toString(),
        icon: Icons.shopping_bag_outlined,
        iconBgColor: _amberBg,
        iconColor: _amberIcon,
        valueColor: _darkText,
      ),
      _SummaryCardItem(
        label: 'To Invoice',
        value: data.toInvoiceCount.toString(),
        icon: Icons.description_outlined,
        iconBgColor: _sageBg,
        iconColor: _sageIcon,
        valueColor: _darkText,
      ),
      _SummaryCardItem(
        label: 'Quotations',
        value: data.quotationsCount.toString(),
        icon: Icons.assignment_turned_in_outlined,
        iconBgColor: _amberBg,
        iconColor: _amberIcon,
        valueColor: _darkText,
      ),
    ];

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final bool isWide = constraints.maxWidth >= 600;
        final double gap = isWide ? 14 : 8;

        return Row(
          children: [
            for (int i = 0; i < items.length; i++) ...[
              if (i > 0) SizedBox(width: gap),
              Expanded(
                child: isWide
                    ? SizedBox(
                        height: 120,
                        child: _SummaryCard(item: items[i], isWide: true),
                      )
                    : AspectRatio(
                        aspectRatio: 0.9,
                        child: _SummaryCard(item: items[i]),
                      ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _SummaryCardItem {
  const _SummaryCardItem({
    required this.label,
    required this.value,
    required this.icon,
    required this.iconBgColor,
    required this.iconColor,
    required this.valueColor,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color iconBgColor;
  final Color iconColor;
  final Color valueColor;
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.item,
    this.isWide = false,
  });

  final _SummaryCardItem item;
  final bool isWide;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: EdgeInsets.all(isWide ? 14 : 10),
      borderRadius: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: item.iconBgColor,
              shape: BoxShape.circle,
            ),
            child: Icon(
              item.icon,
              color: item.iconColor,
              size: 16,
            ),
          ),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.bottomLeft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    item.label,
                    maxLines: 2,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      height: 1.15,
                      color: SummaryCards._mutedText,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    item.value,
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      height: 1.1,
                      color: item.valueColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
