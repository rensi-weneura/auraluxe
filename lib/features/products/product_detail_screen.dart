import 'dart:convert';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../core/network/api_exceptions.dart';
import 'data/products_repository.dart';
import 'models/product_models.dart';

/// Read-only product detail screen backed by `GET /api/sales/products/<id>`.
class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({
    super.key,
    required this.product,
    this.repository,
  });

  final Product product;
  final ProductsRepository? repository;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  static const Color _backgroundColor = Color(0xFFF5F7F8);
  static const Color _darkText = Color(0xFF202B36);
  static const Color _mutedText = Color(0xFF64748B);
  static const Color _teal = Color(0xFF087F8C);
  static const Color _lightTeal = Color(0xFFE6F4F5);

  late final ProductsRepository _repository;

  ProductDetail? _detail;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? ProductsRepository();
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final detail = await _repository.fetchProductDetail(widget.product.id);
      if (!mounted) return;
      setState(() {
        _detail = detail;
        _isLoading = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'Unable to load product details. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: _darkText,
        elevation: 0,
        title: const Text(
          'Product Details',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: _darkText,
          ),
        ),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: _teal),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.cloud_off_rounded,
                size: 48,
                color: _mutedText,
              ),
              const SizedBox(height: 12),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: _darkText,
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _loadDetail,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _teal,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    final detail = _detail!;
    final imageBytes = _decodeBase64Image(detail.image128 ?? detail.imageUrl);
    final categoryText = detail.categName ?? 'Uncategorized';
    final skuText = detail.defaultCode ?? 'N/A';
    final barcodeText = detail.barcode ?? 'N/A';
    final unitText = detail.uomName ?? 'Units';
    final typeText = _formatProductType(detail.type);
    final descriptionText =
        detail.description ?? 'No description available.';

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ProductImageBanner(imageBytes: imageBytes),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Summary Card: Name, Category, Price, Stock Status
                _DetailCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: _lightTeal,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                categoryText,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: _teal,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          _StockStatusBadge(status: detail.stockStatus),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        detail.name,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: _darkText,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            _formatIndianCurrency(detail.listPrice.round()),
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                              color: _teal,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Padding(
                            padding: const EdgeInsets.only(bottom: 3),
                            child: Text(
                              '/ $unitText',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: _mutedText,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Stock Card: On Hand, Forecasted, Free
                _DetailCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _SectionTitle(
                        icon: Icons.inventory_outlined,
                        title: 'Stock',
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          _StockStatTile(
                            label: 'On Hand',
                            value: _formatQty(detail.qtyAvailable),
                            unit: unitText,
                          ),
                          const _VerticalDivider(),
                          _StockStatTile(
                            label: 'Forecasted',
                            value: _formatQty(detail.virtualAvailable),
                            unit: unitText,
                          ),
                          const _VerticalDivider(),
                          _StockStatTile(
                            label: 'Free',
                            value: _formatQty(detail.freeQty),
                            unit: unitText,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Details Card: Category, Type, SKU, Barcode, Cost, Description
                _DetailCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _SectionTitle(
                        icon: Icons.info_outline_rounded,
                        title: 'Details',
                      ),
                      const SizedBox(height: 12),
                      _KeyValueRow(label: 'Category', value: categoryText),
                      _KeyValueRow(label: 'Product Type', value: typeText),
                      _KeyValueRow(label: 'SKU', value: skuText),
                      _KeyValueRow(label: 'Barcode', value: barcodeText),
                      _KeyValueRow(
                        label: 'Cost Price',
                        value:
                            _formatIndianCurrency(detail.standardPrice.round()),
                        showDivider: false,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Description',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: _mutedText,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        descriptionText,
                        style: const TextStyle(
                          fontSize: 14,
                          height: 1.5,
                          color: Color(0xFF475569),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Taxes Card
                _DetailCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _SectionTitle(
                        icon: Icons.receipt_outlined,
                        title: 'Taxes',
                      ),
                      const SizedBox(height: 12),
                      _TaxGroup(
                        title: 'Customer Taxes',
                        taxes: detail.taxesId,
                      ),
                      const SizedBox(height: 12),
                      _TaxGroup(
                        title: 'Vendor Taxes',
                        taxes: detail.supplierTaxesId,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Variants Card
                _DetailCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _SectionTitle(
                        icon: Icons.style_outlined,
                        title: 'Variants (${detail.variants.length})',
                      ),
                      const SizedBox(height: 12),
                      if (detail.variants.isEmpty)
                        const Text(
                          'No variants available.',
                          style: TextStyle(
                            fontSize: 13,
                            color: _mutedText,
                          ),
                        )
                      else
                        Column(
                          children: List.generate(detail.variants.length, (i) {
                            final variant = detail.variants[i];
                            final isLast = i == detail.variants.length - 1;
                            return Padding(
                              padding: EdgeInsets.only(bottom: isLast ? 0 : 10),
                              child: _VariantTile(
                                variant: variant,
                                unit: unitText,
                              ),
                            );
                          }),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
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

  static String _formatProductType(String? type) {
    switch (type?.toLowerCase()) {
      case 'consu':
        return 'Goods';
      case 'service':
        return 'Service';
      case 'combo':
        return 'Combo';
      default:
        return type ?? 'N/A';
    }
  }

  static String _formatQty(double qty) {
    return qty == qty.roundToDouble()
        ? qty.toInt().toString()
        : qty.toStringAsFixed(2);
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

class _ProductImageBanner extends StatelessWidget {
  const _ProductImageBanner({required this.imageBytes});

  final Uint8List? imageBytes;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 220,
      color: const Color(0xFFEDF1F5),
      child: imageBytes != null
          ? Image.memory(
              imageBytes!,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => const Center(
                child: Icon(
                  Icons.inventory_2_outlined,
                  size: 64,
                  color: Color(0xFF94A3B8),
                ),
              ),
            )
          : const Center(
              child: Icon(
                Icons.inventory_2_outlined,
                size: 64,
                color: Color(0xFF94A3B8),
              ),
            ),
    );
  }
}

class _DetailCard extends StatelessWidget {
  const _DetailCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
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
      child: child,
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({
    required this.icon,
    required this.title,
  });

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          icon,
          size: 18,
          color: _ProductDetailScreenState._teal,
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: _ProductDetailScreenState._darkText,
          ),
        ),
      ],
    );
  }
}

class _StockStatTile extends StatelessWidget {
  const _StockStatTile({
    required this.label,
    required this.value,
    required this.unit,
  });

  final String label;
  final String value;
  final String unit;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: _ProductDetailScreenState._mutedText,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: _ProductDetailScreenState._darkText,
            ),
          ),
          Text(
            unit,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11,
              color: _ProductDetailScreenState._mutedText,
            ),
          ),
        ],
      ),
    );
  }
}

class _VerticalDivider extends StatelessWidget {
  const _VerticalDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 44,
      margin: const EdgeInsets.symmetric(horizontal: 10),
      color: const Color(0xFFE2E8F0),
    );
  }
}

class _KeyValueRow extends StatelessWidget {
  const _KeyValueRow({
    required this.label,
    required this.value,
    this.showDivider = true,
  });

  final String label;
  final String value;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 2,
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 13,
                    color: _ProductDetailScreenState._mutedText,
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
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: _ProductDetailScreenState._darkText,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (showDivider)
          const Divider(
            height: 1,
            thickness: 0.6,
            color: Color(0xFFE2E8F0),
          ),
      ],
    );
  }
}

class _TaxGroup extends StatelessWidget {
  const _TaxGroup({
    required this.title,
    required this.taxes,
  });

  final String title;
  final List<ProductTax> taxes;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: _ProductDetailScreenState._mutedText,
          ),
        ),
        const SizedBox(height: 6),
        if (taxes.isEmpty)
          const Text(
            'None',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: _ProductDetailScreenState._darkText,
            ),
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: taxes
                .map((tax) => _InfoChip(label: tax.name))
                .toList(),
          ),
      ],
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: _ProductDetailScreenState._darkText,
        ),
      ),
    );
  }
}

class _VariantTile extends StatelessWidget {
  const _VariantTile({
    required this.variant,
    required this.unit,
  });

  final ProductVariant variant;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final sku = variant.defaultCode ?? 'N/A';
    final barcode = variant.barcode ?? 'N/A';

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  variant.name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: _ProductDetailScreenState._darkText,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                _ProductDetailScreenState._formatIndianCurrency(
                  variant.listPrice.round(),
                ),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: _ProductDetailScreenState._teal,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'SKU: $sku  •  Barcode: $barcode',
            style: const TextStyle(
              fontSize: 12,
              color: _ProductDetailScreenState._mutedText,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Stock: ${_ProductDetailScreenState._formatQty(variant.qtyAvailable)} $unit',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: _ProductDetailScreenState._darkText,
            ),
          ),
          if (variant.attributes.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: variant.attributes
                  .map((attr) => _InfoChip(label: attr))
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }
}

class _StockStatusBadge extends StatelessWidget {
  const _StockStatusBadge({required this.status});

  final String status;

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

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        status,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
    );
  }
}
