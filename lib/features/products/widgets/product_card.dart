import 'dart:convert';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../models/product_models.dart';

/// Card displaying a single product's thumbnail, name, price, and stock status.
class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.product,
    this.onTap,
    this.onEdit,
  });

  final Product product;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;

  static const Color _mutedText = Color(0xFF66737D);
  static const Color _teal = Color(0xFFC68A48);

  @override
  Widget build(BuildContext context) {
    final imageBytes = _decodeBase64Image(product.image128 ?? product.imageUrl);
    final unitSuffix =
        (product.uomName != null && product.uomName!.isNotEmpty)
            ? ' / ${product.uomName}'
            : '';
    final int displayQty = product.displayQty.toInt();
    final int availableStockQty =
        (product.qtyAvailable - product.displayQty)
            .clamp(0.0, double.infinity)
            .toInt();
    final String stockStatus = availableStockQty > 10
        ? 'In Stock'
        : (availableStockQty >= 1 ? 'Low Stock' : 'Out of Stock');

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF0ECE6)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    _ProductThumbnail(imageBytes: imageBytes),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: EdgeInsets.only(
                              right: onEdit != null ? 24 : 0,
                            ),
                            child: Text(
                              product.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                height: 1.3,
                                color: Color(0xFF202B36),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          RichText(
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: _formatIndianCurrency(
                                    product.listPrice.round(),
                                  ),
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: _teal,
                                  ),
                                ),
                                if (unitSuffix.isNotEmpty)
                                  TextSpan(
                                    text: unitSuffix,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color: _mutedText,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              _StockPill(
                                status: stockStatus,
                                qty: availableStockQty,
                              ),
                              if (product.isDisplay || displayQty > 0)
                                _DisplayPill(
                                  qty: displayQty,
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: Color(0xFFCBD5E1),
                      size: 20,
                    ),
                  ],
                ),
              ),
            ),
            if (onEdit != null)
              Positioned(
                top: 4,
                right: 4,
                child: IconButton(
                  onPressed: onEdit,
                  tooltip: 'Edit Product',
                  visualDensity: VisualDensity.compact,
                  constraints: const BoxConstraints(
                    minWidth: 32,
                    minHeight: 32,
                  ),
                  padding: EdgeInsets.zero,
                  icon: const Icon(
                    Icons.edit_outlined,
                    color: _teal,
                    size: 18,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  static Uint8List? _decodeBase64Image(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      final base64Part = raw.contains(',') ? raw.split(',').last : raw;
      return base64Decode(base64Part);
    } catch (_) {
      return null;
    }
  }

  static String _formatIndianCurrency(int amount) {
    final digits = amount.toString();
    if (digits.length <= 3) {
      return '₹$digits';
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
    return '₹$buffer,$lastThree';
  }
}

class _ProductThumbnail extends StatelessWidget {
  const _ProductThumbnail({required this.imageBytes});

  final Uint8List? imageBytes;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: const Color(0xFFFAF1E6),
        borderRadius: BorderRadius.circular(14),
      ),
      clipBehavior: Clip.antiAlias,
      child: imageBytes != null
          ? Image.memory(
              imageBytes!,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const Icon(
                Icons.inventory_2_outlined,
                color: Color(0xFFC68A4D),
                size: 24,
              ),
            )
          : const Icon(
              Icons.inventory_2_outlined,
              color: Color(0xFFC68A4D),
              size: 24,
            ),
    );
  }
}

class _StockPill extends StatelessWidget {
  const _StockPill({
    required this.status,
    required this.qty,
  });

  final String status;
  final int qty;

  @override
  Widget build(BuildContext context) {
    final Color backgroundColor;
    final Color textColor;

    switch (status) {
      case 'In Stock':
        backgroundColor = const Color(0xFFE6F7ED);
        textColor = const Color(0xFF168653);
      case 'Low Stock':
        backgroundColor = const Color(0xFFFEF3C7);
        textColor = const Color(0xFFB45309);
      default:
        backgroundColor = const Color(0xFFFEE2E2);
        textColor = const Color(0xFFB91C1C);
    }

    final label = qty > 0 ? '$status · $qty' : status;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
    );
  }
}

class _DisplayPill extends StatelessWidget {
  const _DisplayPill({required this.qty});

  final int qty;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFFAF1E6),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        'Display · $qty',
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: Color(0xFFC68A48),
        ),
      ),
    );
  }
}
