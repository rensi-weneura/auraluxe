import 'package:material_ui/material_ui.dart';

import '../models/sales_order_models.dart';
import '../theme/sales_order_theme.dart';

/// Ledger-style row for a completed [SalesOrderLine] (no card box).
class OrderLineCompactRow extends StatelessWidget {
  const OrderLineCompactRow({
    super.key,
    required this.index,
    required this.line,
    this.currencySymbol = '₹',
    required this.onEdit,
    required this.onDelete,
  });

  final int index;
  final SalesOrderLine line;
  final String currencySymbol;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  static String _formatNumber(double value) {
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    return value.toString();
  }

  void _showDetailsDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: SalesOrderTheme.cardWhite,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            'Order Line Details',
            style: TextStyle(
              color: SalesOrderTheme.textDark,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _DetailRow(label: 'Product Name', value: line.product.name),
              const Divider(height: 16, color: SalesOrderTheme.borderSubtle),
              _DetailRow(
                label: 'Quantity',
                value: _formatNumber(line.quantity),
              ),
              const Divider(height: 16, color: SalesOrderTheme.borderSubtle),
              _DetailRow(
                label: 'Price',
                value: SalesOrderFormatters.formatCurrency(
                  line.unitPrice,
                  symbol: currencySymbol,
                ),
              ),
              const Divider(height: 16, color: SalesOrderTheme.borderSubtle),
              _DetailRow(label: 'Unit', value: line.unitOfMeasure),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text(
                'Close',
                style: TextStyle(
                  color: SalesOrderTheme.primaryTeal,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Material(
          color: Colors.transparent,
          child: InkWell(
            key: Key('order_line_compact_row_$index'),
            onTap: () => _showDetailsDialog(context),
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: SalesOrderTheme.primaryTealTint,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${index + 1}',
                      style: const TextStyle(
                        color: SalesOrderTheme.primaryTeal,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      line.product.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: SalesOrderTheme.textDark,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    key: Key('edit_line_button_$index'),
                    onTap: onEdit,
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: SalesOrderTheme.primaryTealTint,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.edit_outlined,
                        color: SalesOrderTheme.primaryTeal,
                        size: 17,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    key: Key('delete_line_button_$index'),
                    onTap: onDelete,
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: SalesOrderTheme.errorSurface,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.delete_outline,
                        color: SalesOrderTheme.errorRed,
                        size: 17,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const Divider(
          height: 1,
          thickness: 0.8,
          color: SalesOrderTheme.borderSubtle,
        ),
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Text(
            label,
            style: const TextStyle(
              color: SalesOrderTheme.textMuted,
              fontSize: 13,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 3,
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(
              color: SalesOrderTheme.textDark,
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
