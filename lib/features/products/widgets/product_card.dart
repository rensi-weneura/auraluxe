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
  });

  final Product product;
  final VoidCallback? onTap;

  static const Color _darkText = Color(0xFF202B36);
  static const Color _mutedText = Color(0xFF64748B);
  static const Color _teal = Color(0xFF087F8C);

  @override
  Widget build(BuildContext context) {
    final imageBytes = _decodeBase64Image(product.image128 ?? product.imageUrl);
    final unitSuffix =
        (product.uomName != null && product.uomName!.isNotEmpty)
            ? ' / ${product.uomName}'
            : '';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEEF2F6)),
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
        child: InkWell(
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
                      Text(
                        product.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          height: 1.3,
                          color: _darkText,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: RichText(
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
                          ),
                          const SizedBox(width: 8),
                          _StockPill(
                            status: product.stockStatus,
                            qty: product.qtyAvailable.toInt(),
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
      width: 74,
      height: 74,
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      clipBehavior: Clip.antiAlias,
      child: imageBytes != null
          ? Image.memory(
              imageBytes!,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const Icon(
                Icons.inventory_2_outlined,
                color: Color(0xFF94A3B8),
                size: 28,
              ),
            )
          : const Icon(
              Icons.inventory_2_outlined,
              color: Color(0xFF94A3B8),
              size: 28,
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
        textColor = const Color(0xFF15803D);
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
