import 'package:material_ui/material_ui.dart';

import '../models/sales_order_models.dart';
import '../theme/sales_order_theme.dart';
import 'order_status_badge.dart';

/// State actions available from a sales order card menu.
enum SalesOrderCardAction {
  edit,
  resetToDraft,
  cancel,
  delete,
}

/// Card representing a single sales order in the Sales Orders list.
class SalesOrderCard extends StatelessWidget {
  const SalesOrderCard({
    super.key,
    required this.order,
    required this.onEdit,
    this.onAction,
  });

  final SalesOrder order;
  final VoidCallback onEdit;
  final ValueChanged<SalesOrderCardAction>? onAction;

  @override
  Widget build(BuildContext context) {
    final int lineCount = order.effectiveItemCount;
    final String lineLabel = lineCount == 1 ? '1 item' : '$lineCount items';

    final bool isConfirmed = order.status == SalesOrderStatus.confirmed;

    return Material(
      color: SalesOrderTheme.cardWhite,
      borderRadius: BorderRadius.circular(SalesOrderTheme.cardRadius),
      child: InkWell(
        key: Key('sales_order_card_${order.id}'),
        onTap: isConfirmed ? null : onEdit,
        borderRadius: BorderRadius.circular(SalesOrderTheme.cardRadius),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(SalesOrderTheme.cardRadius),
            border: Border.all(color: SalesOrderTheme.borderSubtle),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Text(
                      order.orderNumber,
                      style: const TextStyle(
                        color: SalesOrderTheme.textDark,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.1,
                      ),
                    ),
                  ),
                  OrderStatusBadge(
                    status: order.status,
                    labelOverride: order.displayState,
                  ),
                  if (!isConfirmed) ...[
                    const SizedBox(width: 4),
                    IconButton(
                      key: Key('edit_order_button_${order.id}'),
                      onPressed: onEdit,
                      tooltip: 'Edit order',
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(
                        Icons.edit_outlined,
                        color: SalesOrderTheme.primaryTeal,
                        size: 19,
                      ),
                    ),
                  ],
                  if (onAction != null &&
                      order.status != SalesOrderStatus.cancelled)
                    IconButton(
                      key: Key('cancel_order_button_${order.id}'),
                      onPressed: () => onAction!(SalesOrderCardAction.cancel),
                      tooltip: 'Cancel order',
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(
                        Icons.cancel_outlined,
                        color: SalesOrderTheme.errorRed,
                        size: 19,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(
                    Icons.business_outlined,
                    size: 16,
                    color: SalesOrderTheme.textMuted,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      order.customer.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: SalesOrderTheme.textDark,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              if (order.userName.trim().isNotEmpty) ...[
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(
                      Icons.person_outline,
                      size: 15,
                      color: SalesOrderTheme.textMuted,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Created by ${order.userName.trim()}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: SalesOrderTheme.textMuted,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              const Divider(
                height: 1,
                thickness: 1,
                color: SalesOrderTheme.backgroundSoft,
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.calendar_today_outlined,
                              size: 14,
                              color: SalesOrderTheme.textMuted,
                            ),
                            const SizedBox(width: 5),
                            Flexible(
                              child: Text(
                                SalesOrderFormatters.formatDate(
                                  order.orderDate,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: SalesOrderTheme.textMuted,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                        Text(
                          '• $lineLabel',
                          style: const TextStyle(
                            color: SalesOrderTheme.textMuted,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    SalesOrderFormatters.formatCurrency(
                      order.totalAmount,
                      symbol: order.currencySymbol,
                    ),
                    style: const TextStyle(
                      color: SalesOrderTheme.textDark,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
