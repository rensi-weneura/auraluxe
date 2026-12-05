import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../core/network/api_exceptions.dart';
import '../models/sales_order_models.dart';
import '../theme/sales_order_theme.dart';

/// Compact searchable product selector powered by `GET /api/sales/products?search=...`.
class SearchableProductField extends StatelessWidget {
  const SearchableProductField({
    super.key,
    required this.initialProducts,
    required this.onSearchProducts,
    required this.selectedProduct,
    required this.currencySymbol,
    required this.onProductSelected,
  });

  final List<Product> initialProducts;
  final Future<List<Product>> Function(String query)? onSearchProducts;
  final Product? selectedProduct;
  final String currencySymbol;
  final ValueChanged<Product> onProductSelected;

  Future<void> _openPicker(
    BuildContext context,
    FormFieldState<Product> field,
  ) async {
    final Product? picked = await showDialog<Product>(
      context: context,
      builder: (BuildContext dialogContext) {
        return _ProductPickerDialog(
          initialProducts: initialProducts,
          onSearchProducts: onSearchProducts,
          selectedProduct: selectedProduct,
          currencySymbol: currencySymbol,
        );
      },
    );

    if (picked == null) {
      return;
    }

    field.didChange(picked);
    onProductSelected(picked);
  }

  @override
  Widget build(BuildContext context) {
    return FormField<Product>(
      key: const Key('sheet_product_dropdown'),
      initialValue: selectedProduct,
      validator: (_) {
        if (selectedProduct == null) {
          return 'Please select a product';
        }
        return null;
      },
      builder: (FormFieldState<Product> field) {
        return InkWell(
          onTap: () => _openPicker(context, field),
          borderRadius: BorderRadius.circular(SalesOrderTheme.fieldRadius),
          child: InputDecorator(
            isEmpty: false,
            decoration: SalesOrderTheme.inputDecoration(
              labelText: 'Product *',
              prefixIcon: Icons.inventory_2_outlined,
              suffixIcon: const Icon(
                Icons.arrow_drop_down_rounded,
                color: SalesOrderTheme.textMuted,
              ),
            ).copyWith(
              floatingLabelBehavior: FloatingLabelBehavior.always,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 14,
              ),
              errorText: field.errorText,
            ),
            child: Text(
              selectedProduct?.displayLabel ?? 'Select product',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: selectedProduct != null
                    ? SalesOrderTheme.textDark
                    : SalesOrderTheme.textMuted,
                fontSize: 14.5,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ProductPickerDialog extends StatefulWidget {
  const _ProductPickerDialog({
    required this.initialProducts,
    required this.onSearchProducts,
    required this.selectedProduct,
    required this.currencySymbol,
  });

  final List<Product> initialProducts;
  final Future<List<Product>> Function(String query)? onSearchProducts;
  final Product? selectedProduct;
  final String currencySymbol;

  @override
  State<_ProductPickerDialog> createState() => _ProductPickerDialogState();
}

class _ProductPickerDialogState extends State<_ProductPickerDialog> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;
  List<Product> _products = <Product>[];
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _products = widget.initialProducts;
    if (_products.isEmpty && widget.onSearchProducts != null) {
      _performSearch('');
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _performSearch(String query) async {
    final Future<List<Product>> Function(String query)? searchFn =
        widget.onSearchProducts;
    if (searchFn == null) {
      final String normalized = query.trim().toLowerCase();
      setState(() {
        _products = normalized.isEmpty
            ? widget.initialProducts
            : widget.initialProducts.where((Product p) {
                return p.name.toLowerCase().contains(normalized) ||
                    p.barcode.toLowerCase().contains(normalized);
              }).toList();
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final String trimmed = query.trim();
      List<Product> results = await searchFn(trimmed);
      if (!mounted) {
        return;
      }
      if (trimmed.isNotEmpty &&
          results.isEmpty &&
          widget.initialProducts.isNotEmpty) {
        final String normalized = trimmed.toLowerCase();
        results = widget.initialProducts.where((Product p) {
          return p.name.toLowerCase().contains(normalized) ||
              p.barcode.toLowerCase().contains(normalized);
        }).toList();
      }
      setState(() {
        _products = results;
        _isLoading = false;
      });
    } on ApiException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _errorMessage = error.message;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _errorMessage = 'Failed to search products.';
        _isLoading = false;
      });
    }
  }

  void _onQueryChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      _performSearch(value);
    });
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: SalesOrderTheme.cardWhite,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: SalesOrderTheme.borderSubtle),
      ),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460, maxHeight: 480),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 10, 10),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Select Product',
                      style: TextStyle(
                        color: SalesOrderTheme.textDark,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    tooltip: 'Close',
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(
                      Icons.close,
                      color: SalesOrderTheme.textMuted,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
              child: TextField(
                key: const Key('product_search_field'),
                controller: _searchController,
                onChanged: _onQueryChanged,
                style: const TextStyle(
                  color: SalesOrderTheme.textDark,
                  fontSize: 14,
                ),
                decoration: SalesOrderTheme.inputDecoration(
                  labelText: 'Search products',
                  hintText: 'Search by name or barcode...',
                  prefixIcon: Icons.search,
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          key: const Key('product_search_clear_button'),
                          onPressed: () {
                            _searchController.clear();
                            _performSearch('');
                          },
                          tooltip: 'Clear search',
                          icon: const Icon(
                            Icons.close,
                            color: SalesOrderTheme.textMuted,
                            size: 18,
                          ),
                        )
                      : null,
                ),
              ),
            ),
            const Divider(
              height: 1,
              thickness: 1,
              color: SalesOrderTheme.borderSubtle,
            ),
            Flexible(child: _buildProductList()),
          ],
        ),
      ),
    );
  }

  Widget _buildProductList() {
    if (_isLoading) {
      return const Padding(
        padding: EdgeInsets.all(28),
        child: Center(
          child: CircularProgressIndicator(color: SalesOrderTheme.primaryTeal),
        ),
      );
    }

    if (_errorMessage != null) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: SalesOrderTheme.errorRed,
                fontSize: 13.5,
              ),
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () => _performSearch(_searchController.text),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (_products.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Text(
          'No products match your search.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: SalesOrderTheme.textMuted,
            fontSize: 13.5,
          ),
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      padding: const EdgeInsets.symmetric(vertical: 4),
      itemCount: _products.length,
      separatorBuilder: (_, _) => const Divider(
        height: 1,
        thickness: 1,
        color: SalesOrderTheme.backgroundSoft,
      ),
      itemBuilder: (BuildContext context, int index) {
        final Product product = _products[index];
        final bool isSelected = product == widget.selectedProduct;
        final String priceText = SalesOrderFormatters.formatCurrency(
          product.unitPrice,
          symbol: widget.currencySymbol,
        );

        return ListTile(
          key: Key('product_option_${product.id}'),
          dense: true,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 4,
          ),
          title: Text(
            product.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: isSelected
                  ? SalesOrderTheme.primaryTeal
                  : SalesOrderTheme.textDark,
              fontSize: 14.5,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
            ),
          ),
          subtitle: Text(
            <String>[
              if (product.sku.isNotEmpty) 'SKU: ${product.sku}',
              priceText,
              if (product.defaultUom.isNotEmpty) product.defaultUom,
            ].join(' • '),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: SalesOrderTheme.textMuted,
              fontSize: 12.5,
            ),
          ),
          trailing: isSelected
              ? const Icon(
                  Icons.check_circle,
                  color: SalesOrderTheme.primaryTeal,
                  size: 19,
                )
              : Text(
                  priceText,
                  style: const TextStyle(
                    color: SalesOrderTheme.primaryTeal,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
          onTap: () => Navigator.of(context).pop(product),
        );
      },
    );
  }
}
