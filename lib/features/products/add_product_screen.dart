import 'package:material_ui/material_ui.dart';

import '../../core/network/api_exceptions.dart';
import '../sales_orders/widgets/barcode_scanner_screen.dart';
import 'data/products_repository.dart';
import 'models/product_models.dart';

/// Screen for adding or editing a product with categories loaded from the API.
class AddProductScreen extends StatefulWidget {
  const AddProductScreen({
    super.key,
    this.repository,
    this.existingProduct,
  });

  final ProductsRepository? repository;
  final Product? existingProduct;

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  static const Color _backgroundColor = Color(0xFFFAF8F5);
  static const Color _darkText = Color(0xFF202B36);
  static const Color _mutedText = Color(0xFF66737D);
  static const Color _primary = Color(0xFFC68A48);
  static const Color _borderColor = Color(0xFFE7E2DA);

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _barcodeController = TextEditingController();
  final TextEditingController _categoryController = TextEditingController();

  late final ProductsRepository _repository;

  List<ProductCategory> _categories = const <ProductCategory>[];
  ProductCategory? _selectedCategory;
  bool _isLoadingCategories = true;
  bool _isSaving = false;
  String? _categoryError;

  bool get _isEditing => widget.existingProduct != null;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? ProductsRepository();
    final existing = widget.existingProduct;
    if (existing != null) {
      _nameController.text = existing.name;
      _priceController.text = existing.listPrice == existing.listPrice.roundToDouble()
          ? existing.listPrice.toInt().toString()
          : existing.listPrice.toString();
      _barcodeController.text = existing.barcode ?? '';
    }
    _loadCategories();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _barcodeController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  Future<void> _loadCategories() async {
    setState(() {
      _isLoadingCategories = true;
      _categoryError = null;
    });

    try {
      final fetched = await _repository.fetchCategories();
      if (!mounted) return;
      ProductCategory? preselected = _selectedCategory;
      final existing = widget.existingProduct;
      if (preselected == null && existing != null) {
        for (final category in fetched) {
          if (existing.categId != null && category.id == existing.categId) {
            preselected = category;
            break;
          }
          if (existing.categName != null &&
              category.name == existing.categName) {
            preselected = category;
            break;
          }
        }
      }
      setState(() {
        _categories = fetched;
        _selectedCategory = preselected;
        if (preselected != null) {
          _categoryController.text = _categoryLabel(preselected);
        }
        _isLoadingCategories = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoadingCategories = false;
        _categoryError = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoadingCategories = false;
        _categoryError = 'Unable to load categories.';
      });
    }
  }

  Future<void> _scanBarcode() async {
    final String? scanned = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (_) => const BarcodeScannerScreen(),
      ),
    );
    if (!mounted || scanned == null || scanned.trim().isEmpty) return;
    setState(() {
      _barcodeController.text = scanned.trim();
    });
  }

  Future<void> _onSavePressed() async {
    if (_isSaving) return;
    if (!(_formKey.currentState?.validate() ?? false) ||
        _selectedCategory == null) {
      return;
    }

    final double? listPrice = double.tryParse(_priceController.text.trim());
    if (listPrice == null) return;

    setState(() => _isSaving = true);

    try {
      if (_isEditing) {
        await _repository.updateProduct(
          productId: widget.existingProduct!.id,
          name: _nameController.text.trim(),
          listPrice: listPrice,
          categId: _selectedCategory!.id,
          barcode: _barcodeController.text.trim(),
        );
      } else {
        await _repository.createProduct(
          name: _nameController.text.trim(),
          listPrice: listPrice,
          categId: _selectedCategory!.id,
          barcode: _barcodeController.text.trim(),
        );
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              _isEditing
                  ? 'Product updated successfully.'
                  : 'Product added successfully.',
            ),
          ),
        );
      Navigator.of(context).pop(true);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(error.message)));
    } catch (_) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              _isEditing
                  ? 'Unable to update product. Please try again.'
                  : 'Unable to add product. Please try again.',
            ),
          ),
        );
    }
  }

  InputDecoration _fieldDecoration({
    required String hintText,
    Widget? prefixIcon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: const TextStyle(color: _mutedText, fontSize: 14),
      filled: true,
      fillColor: Colors.white,
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: _borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: _borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: _primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        foregroundColor: _darkText,
        elevation: 0,
        title: Text(
          _isEditing ? 'Edit Product' : 'Add Product',
          style: const TextStyle(
            color: _darkText,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, thickness: 1, color: _borderColor),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFF0ECE6)),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x0A000000),
                    blurRadius: 10,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _FieldLabel('Product Name'),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _nameController,
                    textInputAction: TextInputAction.next,
                    decoration: _fieldDecoration(
                      hintText: 'Enter product name',
                      prefixIcon: const Icon(
                        Icons.inventory_2_outlined,
                        color: _mutedText,
                        size: 20,
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter product name';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  const _FieldLabel('Price'),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _priceController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    textInputAction: TextInputAction.next,
                    decoration: _fieldDecoration(
                      hintText: '0.00',
                      prefixIcon: const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 14),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '₹',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: _darkText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    validator: (value) {
                      final trimmed = value?.trim() ?? '';
                      if (trimmed.isEmpty) {
                        return 'Please enter price';
                      }
                      final parsed = double.tryParse(trimmed);
                      if (parsed == null || parsed < 0) {
                        return 'Please enter a valid price';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  const _FieldLabel('Category Name'),
                  const SizedBox(height: 6),
                  _buildCategoryDropdown(),
                  const SizedBox(height: 16),
                  const _FieldLabel('Barcode Number'),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _barcodeController,
                    textInputAction: TextInputAction.done,
                    decoration: _fieldDecoration(
                      hintText: 'Enter or scan barcode number',
                      prefixIcon: const Icon(
                        Icons.qr_code_2_rounded,
                        color: _mutedText,
                        size: 20,
                      ),
                      suffixIcon: IconButton(
                        onPressed: _scanBarcode,
                        tooltip: 'Scan barcode',
                        icon: const Icon(
                          Icons.qr_code_scanner_rounded,
                          color: _primary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: _isSaving ? null : _onSavePressed,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: _isSaving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              _isEditing ? 'Update Product' : 'Save Product',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryDropdown() {
    if (_isLoadingCategories) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _borderColor),
        ),
        child: const Row(
          children: [
            SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: _primary,
              ),
            ),
            SizedBox(width: 10),
            Text(
              'Loading categories...',
              style: TextStyle(fontSize: 14, color: _mutedText),
            ),
          ],
        ),
      );
    }

    if (_categoryError != null) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.redAccent),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                _categoryError!,
                style: const TextStyle(fontSize: 13, color: Colors.redAccent),
              ),
            ),
            TextButton(
              onPressed: _loadCategories,
              child: const Text('Retry', style: TextStyle(color: _primary)),
            ),
          ],
        ),
      );
    }

    return FormField<ProductCategory>(
      key: ValueKey<int?>(_selectedCategory?.id),
      initialValue: _selectedCategory,
      validator: (_) {
        if (_selectedCategory == null) {
          return 'Please select a category';
        }
        return null;
      },
      builder: (FormFieldState<ProductCategory> field) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DropdownMenu<ProductCategory>(
              controller: _categoryController,
              initialSelection: _selectedCategory,
              expandedInsets: EdgeInsets.zero,
              menuHeight: 280,
              enableFilter: true,
              enableSearch: true,
              requestFocusOnTap: true,
              hintText: 'Select category',
              leadingIcon: const Icon(
                Icons.category_outlined,
                color: _mutedText,
                size: 20,
              ),
              trailingIcon: const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: _mutedText,
              ),
              textStyle: const TextStyle(fontSize: 14, color: _darkText),
              inputDecorationTheme: InputDecorationTheme(
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 14,
                ),
                hintStyle: const TextStyle(color: _mutedText, fontSize: 14),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(
                    color: field.hasError ? Colors.redAccent : _borderColor,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(
                    color: field.hasError ? Colors.redAccent : _primary,
                    width: 1.5,
                  ),
                ),
              ),
              menuStyle: MenuStyle(
                backgroundColor: const WidgetStatePropertyAll<Color>(
                  Colors.white,
                ),
                shape: WidgetStatePropertyAll<RoundedRectangleBorder>(
                  RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: const BorderSide(color: _borderColor),
                  ),
                ),
              ),
              dropdownMenuEntries: _categories.map((category) {
                return DropdownMenuEntry<ProductCategory>(
                  value: category,
                  label: _categoryLabel(category),
                );
              }).toList(),
              onSelected: (ProductCategory? value) {
                FocusScope.of(context).unfocus();
                setState(() {
                  _selectedCategory = value;
                });
                field.didChange(value);
              },
            ),
            if (field.hasError) ...[
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.only(left: 12),
                child: Text(
                  field.errorText!,
                  style: const TextStyle(
                    color: Colors.redAccent,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  static String _categoryLabel(ProductCategory category) {
    return (category.completeName != null &&
            category.completeName!.trim().isNotEmpty)
        ? category.completeName!
        : category.name;
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: Color(0xFF202B36),
      ),
    );
  }
}
