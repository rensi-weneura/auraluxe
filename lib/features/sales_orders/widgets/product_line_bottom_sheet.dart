import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/lookup_models.dart';
import '../models/sales_order_models.dart';
import '../theme/sales_order_theme.dart';
import 'searchable_product_field.dart';

/// Modal bottom sheet form for adding or editing a [SalesOrderLine].
///
/// Returns the validated [SalesOrderLine] on save, or `null` when cancelled/dismissed.
class ProductLineBottomSheet extends StatefulWidget {
  const ProductLineBottomSheet({
    super.key,
    required this.products,
    this.onSearchProducts,
    required this.uoms,
    this.taxes = const <TaxOption>[],
    this.currencySymbol = '₹',
    this.existingLine,
  });

  final List<Product> products;
  final Future<List<Product>> Function(String query)? onSearchProducts;
  final List<UomOption> uoms;
  final List<TaxOption> taxes;
  final String currencySymbol;
  final SalesOrderLine? existingLine;

  static Future<SalesOrderLine?> show(
    BuildContext context, {
    required List<Product> products,
    Future<List<Product>> Function(String query)? onSearchProducts,
    required List<UomOption> uoms,
    List<TaxOption> taxes = const <TaxOption>[],
    String currencySymbol = '₹',
    SalesOrderLine? existingLine,
  }) {
    return showModalBottomSheet<SalesOrderLine>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      isDismissible: true,
      enableDrag: true,
      backgroundColor: Colors.transparent,
      constraints: const BoxConstraints(maxWidth: double.infinity),
      builder: (BuildContext sheetContext) {
        return ProductLineBottomSheet(
          products: products,
          onSearchProducts: onSearchProducts,
          uoms: uoms,
          taxes: taxes,
          currencySymbol: currencySymbol,
          existingLine: existingLine,
        );
      },
    );
  }

  @override
  State<ProductLineBottomSheet> createState() => _ProductLineBottomSheetState();
}

class _ProductLineBottomSheetState extends State<ProductLineBottomSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _quantityController;
  late final TextEditingController _unitPriceController;
  late final TextEditingController _discountController;

  Product? _selectedProduct;
  UomOption? _selectedUom;
  TaxOption? _selectedTax;

  bool get _isEditing => widget.existingLine != null;

  @override
  void initState() {
    super.initState();
    final SalesOrderLine? existing = widget.existingLine;
    if (existing != null) {
      _selectedProduct = _matchProduct(existing.product);
      _selectedUom = _resolveUom(
        uomId: existing.unitOfMeasureId,
        uomName: existing.unitOfMeasure,
        product: _selectedProduct,
      );
      if (existing.taxIds.isNotEmpty && widget.taxes.isNotEmpty) {
        for (final TaxOption tax in widget.taxes) {
          if (existing.taxIds.contains(tax.id)) {
            _selectedTax = tax;
            break;
          }
        }
      }
      _quantityController = TextEditingController(
        text: _formatNumber(existing.quantity),
      );
      _unitPriceController = TextEditingController(
        text: existing.unitPrice.toStringAsFixed(2),
      );
      _discountController = TextEditingController(
        text: _formatNumber(existing.discountPercent),
      );
    } else {
      _selectedProduct = null;
      _selectedUom = widget.uoms.isNotEmpty ? widget.uoms.first : null;
      _quantityController = TextEditingController(text: '1');
      _unitPriceController = TextEditingController();
      _discountController = TextEditingController(text: '0');
    }
  }

  Product _matchProduct(Product target) {
    for (final Product p in widget.products) {
      if (p.id == target.id) {
        return p;
      }
    }
    return target;
  }

  UomOption? _resolveUom({
    int? uomId,
    required String uomName,
    Product? product,
  }) {
    final List<UomOption> pool = <UomOption>[
      ...?product?.allowedUoms,
      ...widget.uoms,
    ];
    if (uomId != null) {
      for (final UomOption u in pool) {
        if (u.id == uomId) {
          return u;
        }
      }
    }
    for (final UomOption u in pool) {
      if (u.name.toLowerCase() == uomName.toLowerCase()) {
        return u;
      }
    }
    return UomOption(id: uomId ?? 0, name: uomName);
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _unitPriceController.dispose();
    _discountController.dispose();
    super.dispose();
  }

  double get _quantity => double.tryParse(_quantityController.text.trim()) ?? 0.0;

  double get _unitPrice =>
      double.tryParse(_unitPriceController.text.trim()) ?? 0.0;

  double get _discountPercent {
    final double parsed =
        double.tryParse(_discountController.text.trim()) ?? 0.0;
    return parsed.clamp(0.0, 100.0);
  }

  double get _grossAmount => _quantity * _unitPrice;

  double get _discountAmount => _grossAmount * (_discountPercent / 100.0);

  double get _lineSubtotal => _grossAmount - _discountAmount;

  static String _formatNumber(double value) {
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    return value.toString();
  }

  Future<void> _saveLine() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    final Product? product = _selectedProduct;
    if (product == null) {
      return;
    }

    final bool usesDisplayStock =
        (product.isDisplay || product.displayQty > 0) &&
            (product.availableWarehouseQty <= 0 ||
                _quantity > product.availableWarehouseQty);
    if (usesDisplayStock) {
      final bool? confirmed = await showDialog<bool>(
        context: context,
        builder: (BuildContext dialogContext) {
          return AlertDialog(
            backgroundColor: SalesOrderTheme.cardWhite,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: const Text(
              'Display Stock',
              style: TextStyle(
                color: SalesOrderTheme.textDark,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            content: const Text(
              'Your sales order is getting this product from display stock. Do you want to create this sales order line?',
              style: TextStyle(
                color: SalesOrderTheme.textMuted,
                fontSize: 14,
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: const Text(
                  'No',
                  style: TextStyle(color: SalesOrderTheme.textMuted),
                ),
              ),
              FilledButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                style: FilledButton.styleFrom(
                  backgroundColor: SalesOrderTheme.primaryTeal,
                  foregroundColor: SalesOrderTheme.cardWhite,
                ),
                child: const Text('Yes'),
              ),
            ],
          );
        },
      );

      if (!mounted) return;
      if (confirmed == false) {
        Navigator.of(context).pop();
        return;
      }
      if (confirmed != true) {
        return;
      }
    }

    final UomOption uom = _selectedUom ??
        UomOption(
          id: product.defaultUomId ?? 0,
          name: product.defaultUom,
        );

    final List<int> taxIds = _selectedTax != null
        ? <int>[_selectedTax!.id]
        : (widget.existingLine?.taxIds ??
            product.taxes.map((TaxOption t) => t.id).toList());

    final SalesOrderLine savedLine = SalesOrderLine(
      id: widget.existingLine?.id,
      product: product,
      quantity: _quantity,
      unitOfMeasureId: uom.id > 0 ? uom.id : product.defaultUomId,
      unitOfMeasure: uom.name,
      unitPrice: _unitPrice,
      discountPercent: _discountPercent,
      taxIds: taxIds,
      taxes: _selectedTax != null
          ? <TaxOption>[_selectedTax!]
          : (widget.existingLine?.taxes ?? product.taxes),
    );

    Navigator.of(context).pop(savedLine);
  }

  @override
  Widget build(BuildContext context) {
    final List<Product> availableProducts =
        _selectedProduct != null && !widget.products.contains(_selectedProduct)
            ? <Product>[_selectedProduct!, ...widget.products]
            : widget.products;

    final double viewInsetsBottom = MediaQuery.viewInsetsOf(context).bottom;
    final double maxSheetHeight = MediaQuery.sizeOf(context).height * 0.88;

    return Padding(
      padding: EdgeInsets.only(bottom: viewInsetsBottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: double.infinity,
          maxHeight: maxSheetHeight,
        ),
        child: Material(
            key: const Key('product_line_bottom_sheet'),
            color: SalesOrderTheme.cardWhite,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            clipBehavior: Clip.antiAlias,
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 10),
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: SalesOrderTheme.borderSubtle,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 10, 10, 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            _isEditing
                                ? 'Edit Product Line'
                                : 'Add Product Line',
                            style: const TextStyle(
                              color: SalesOrderTheme.textDark,
                              fontSize: 17.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        IconButton(
                          key: const Key('line_sheet_close_button'),
                          onPressed: () => Navigator.of(context).pop(),
                          tooltip: 'Close',
                          icon: const Icon(
                            Icons.close,
                            color: SalesOrderTheme.textMuted,
                            size: 22,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: SalesOrderTheme.borderSubtle,
                  ),
                  Flexible(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            SearchableProductField(
                              initialProducts: availableProducts,
                              onSearchProducts: widget.onSearchProducts,
                              selectedProduct: _selectedProduct,
                              currencySymbol: widget.currencySymbol,
                              onProductSelected: (Product selected) {
                                setState(() {
                                  _selectedProduct = selected;
                                  _selectedUom = _resolveUom(
                                    uomId: selected.defaultUomId,
                                    uomName: selected.defaultUom,
                                    product: selected,
                                  );
                                  _unitPriceController.text =
                                      selected.unitPrice.toStringAsFixed(2);
                                  if (selected.taxes.isNotEmpty) {
                                    _selectedTax = selected.taxes.first;
                                  }
                                });
                              },
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              key: const Key('sheet_quantity_field'),
                              controller: _quantityController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              inputFormatters: <TextInputFormatter>[
                                FilteringTextInputFormatter.allow(
                                  RegExp(r'^\d*\.?\d{0,2}'),
                                ),
                              ],
                              style: const TextStyle(
                                color: SalesOrderTheme.textDark,
                                fontSize: 14.5,
                              ),
                              decoration: SalesOrderTheme.inputDecoration(
                                labelText: 'Quantity *',
                                hintText: '1',
                              ),
                              onChanged: (_) => setState(() {}),
                              validator: (String? value) {
                                final double? parsed =
                                    double.tryParse(value?.trim() ?? '');
                                if (parsed == null || parsed <= 0) {
                                  return 'Qty > 0';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 14),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  flex: 6,
                                  child: TextFormField(
                                    key: const Key('sheet_unit_price_field'),
                                    controller: _unitPriceController,
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                    inputFormatters: <TextInputFormatter>[
                                      FilteringTextInputFormatter.allow(
                                        RegExp(r'^\d*\.?\d{0,2}'),
                                      ),
                                    ],
                                    style: const TextStyle(
                                      color: SalesOrderTheme.textDark,
                                      fontSize: 14.5,
                                    ),
                                    decoration: SalesOrderTheme.inputDecoration(
                                      labelText: 'Unit Price *',
                                      hintText: '0.00',
                                    ).copyWith(
                                      prefixText: '${widget.currencySymbol} ',
                                    ),
                                    onChanged: (_) => setState(() {}),
                                    validator: (String? value) {
                                      final double? parsed =
                                          double.tryParse(value?.trim() ?? '');
                                      if (parsed == null || parsed < 0) {
                                        return 'Enter price';
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  flex: 5,
                                  child: TextFormField(
                                    key: const Key('sheet_discount_field'),
                                    controller: _discountController,
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                    inputFormatters: <TextInputFormatter>[
                                      FilteringTextInputFormatter.allow(
                                        RegExp(r'^\d*\.?\d{0,2}'),
                                      ),
                                    ],
                                    style: const TextStyle(
                                      color: SalesOrderTheme.textDark,
                                      fontSize: 14.5,
                                    ),
                                    decoration: SalesOrderTheme.inputDecoration(
                                      labelText: 'Discount (%)',
                                      hintText: '0',
                                    ).copyWith(suffixText: '%'),
                                    onChanged: (_) => setState(() {}),
                                    validator: (String? value) {
                                      final String trimmed =
                                          value?.trim() ?? '';
                                      if (trimmed.isEmpty) {
                                        return null;
                                      }
                                      final double? parsed =
                                          double.tryParse(trimmed);
                                      if (parsed == null ||
                                          parsed < 0 ||
                                          parsed > 100) {
                                        return '0 - 100%';
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: SalesOrderTheme.backgroundSoft,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: SalesOrderTheme.borderSubtle,
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Expanded(
                                    child: Text(
                                      'Line Subtotal',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: SalesOrderTheme.textMuted,
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    SalesOrderFormatters.formatCurrency(
                                      _lineSubtotal,
                                      symbol: widget.currencySymbol,
                                    ),
                                    key: const Key('sheet_line_subtotal'),
                                    style: const TextStyle(
                                      color: SalesOrderTheme.primaryTeal,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: SalesOrderTheme.borderSubtle,
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                    child: Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            key: const Key('sheet_cancel_button'),
                            onPressed: () => Navigator.of(context).pop(),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: SalesOrderTheme.textMuted,
                              side: const BorderSide(
                                color: SalesOrderTheme.borderSubtle,
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 13),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              'Cancel',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: FilledButton.icon(
                            key: const Key('sheet_save_line_button'),
                            onPressed: _saveLine,
                            style: FilledButton.styleFrom(
                              backgroundColor: SalesOrderTheme.primaryTeal,
                              foregroundColor: SalesOrderTheme.cardWhite,
                              padding: const EdgeInsets.symmetric(vertical: 13),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            icon: const Icon(Icons.check, size: 18),
                            label: Text(
                              _isEditing ? 'Done' : 'Done',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
    );
  }
}
