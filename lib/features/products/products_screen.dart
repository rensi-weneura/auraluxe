import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/network/api_exceptions.dart';
import 'add_product_screen.dart';
import 'data/products_repository.dart';
import 'models/product_models.dart';
import 'product_detail_screen.dart';
import 'widgets/category_chips.dart';
import 'widgets/product_card.dart';
import 'widgets/product_search_bar.dart';

/// Screen displaying the live searchable and filterable product catalog.
class ProductsScreen extends StatefulWidget {
  const ProductsScreen({
    super.key,
    this.repository,
    this.isAdmin = false,
    this.onLogout,
  });

  final ProductsRepository? repository;
  final bool isAdmin;
  final VoidCallback? onLogout;

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  static const Color _backgroundColor = Color(0xFFFAF8F5);
  static const Color _darkText = Color(0xFF202B36);
  static const Color _mutedText = Color(0xFF66737D);
  static const Color _teal = Color(0xFFC68A48);
  static const String _allCategoryLabel = 'All';
  static const int _pageSize = 20;

  late final ProductsRepository _repository;
  Timer? _searchDebounce;

  String _searchQuery = '';
  String _selectedCategory = _allCategoryLabel;
  bool _onlyOnDisplay = false;
  List<ProductCategory> _categories = const <ProductCategory>[];
  List<Product> _allProducts = const <Product>[];
  List<Product> _filteredProducts = const <Product>[];
  List<Product> _products = const <Product>[];
  int _visibleCount = _pageSize;
  bool _isLoading = true;
  String? _errorMessage;
  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? ProductsRepository();
    _loadInitialData();
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    await Future.wait([
      _loadCategories(),
      _loadProducts(showLoader: true),
    ]);
  }

  Future<void> _loadCategories() async {
    try {
      final fetched = await _repository.fetchCategories();
      if (!mounted) return;
      setState(() {
        _categories = fetched;
      });
    } catch (_) {
      // Keep the default "All" chip if category lookup fails.
    }
  }

  int? get _selectedCategoryId {
    if (_selectedCategory == _allCategoryLabel) {
      return null;
    }
    for (final category in _categories) {
      if (category.name == _selectedCategory) {
        return category.id;
      }
    }
    return null;
  }

  List<String> get _categoryChipLabels {
    final labels = <String>[_allCategoryLabel];
    for (final category in _categories) {
      if (category.name != _allCategoryLabel &&
          !labels.contains(category.name)) {
        labels.add(category.name);
      }
    }
    return labels;
  }

  List<Product> _filterLocally(
    List<Product> source,
    String query,
    int? categId,
    bool onlyOnDisplay,
  ) {
    final lowerQuery = query.toLowerCase();
    return source.where((product) {
      if (categId != null && product.categId != categId) return false;
      if (onlyOnDisplay && !(product.isDisplay || product.displayQty > 0)) {
        return false;
      }
      if (lowerQuery.isEmpty) return true;
      return product.name.toLowerCase().contains(lowerQuery) ||
          (product.barcode ?? '').toLowerCase().contains(lowerQuery) ||
          (product.defaultCode ?? '').toLowerCase().contains(lowerQuery);
    }).toList();
  }

  Future<void> _loadProducts({bool showLoader = false}) async {
    final requestId = ++_requestId;
    final query = _searchQuery.trim();
    final categId = _selectedCategoryId;

    if (showLoader || _products.isEmpty) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final page = await _repository.fetchProducts(
        search: query,
        categId: categId,
      );
      if (!mounted || requestId != _requestId) return;

      if (query.isEmpty && categId == null) {
        _allProducts = page.products;
      }

      final source = _allProducts.isNotEmpty ? _allProducts : page.products;

      final filtered = _filterLocally(source, query, categId, _onlyOnDisplay);
      setState(() {
        _filteredProducts = filtered;
        _products = filtered.take(_visibleCount).toList();
        _isLoading = false;
        _errorMessage = null;
      });
    } on ApiException catch (error) {
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _isLoading = false;
        _errorMessage = error.message;
      });
    } catch (_) {
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'Unable to load products. Please try again.';
      });
    }
  }

  void _onSearchChanged(String value) {
    _searchQuery = value;
    _visibleCount = _pageSize;
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      _loadProducts();
    });
  }

  void _onCategorySelected(String category) {
    if (_selectedCategory == category) return;
    setState(() {
      _selectedCategory = category;
      _visibleCount = _pageSize;
    });
    _loadProducts(showLoader: true);
  }

  void _toggleDisplayFilter() {
    final nextValue = !_onlyOnDisplay;
    setState(() {
      _onlyOnDisplay = nextValue;
      _visibleCount = _pageSize;
      if (_allProducts.isNotEmpty) {
        final filtered = _filterLocally(
          _allProducts,
          _searchQuery.trim(),
          _selectedCategoryId,
          nextValue,
        );
        _filteredProducts = filtered;
        _products = filtered.take(_visibleCount).toList();
      }
    });
    if (_allProducts.isEmpty) {
      _loadProducts();
    }
  }

  void _loadMore() {
    setState(() {
      _visibleCount += _pageSize;
      _products = _filteredProducts.take(_visibleCount).toList();
    });
  }

  Future<void> _openAddProductScreen() async {
    if (!widget.isAdmin) return;
    final bool? created = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => AddProductScreen(repository: _repository),
      ),
    );
    if (created == true && mounted) {
      await _loadProducts(showLoader: true);
    }
  }

  Future<void> _openEditProductScreen(Product product) async {
    if (!widget.isAdmin) return;
    final bool? updated = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => AddProductScreen(
          repository: _repository,
          existingProduct: product,
        ),
      ),
    );
    if (updated == true && mounted) {
      _allProducts = <Product>[];
      await _loadProducts(showLoader: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      floatingActionButton: widget.isAdmin
          ? FloatingActionButton(
              key: const Key('add_product_fab'),
              onPressed: _openAddProductScreen,
              backgroundColor: _teal,
              foregroundColor: Colors.white,
              tooltip: 'Add Product',
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(Icons.add),
            )
          : null,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Products',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: _darkText,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ProductSearchBar(
                onChanged: _onSearchChanged,
              ),
              const SizedBox(height: 12),
              CategoryChips(
                categories: _categoryChipLabels,
                selectedCategory: _selectedCategory,
                onSelected: _onCategorySelected,
              ),
              const SizedBox(height: 10),
              _DisplayFilterChip(
                isSelected: _onlyOnDisplay,
                onTap: _toggleDisplayFilter,
              ),
              const SizedBox(height: 14),
              Expanded(
                child: _buildBody(),
              ),
            ],
          ),
        ),
      ),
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
                onPressed: _loadInitialData,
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

    if (_products.isEmpty) {
      return RefreshIndicator(
        color: _teal,
        onRefresh: () => _loadProducts(),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            const SizedBox(height: 120),
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _onlyOnDisplay
                        ? 'No display products found'
                        : 'No products found',
                    style: const TextStyle(
                      fontSize: 14,
                      color: _mutedText,
                    ),
                  ),
                  if (_onlyOnDisplay) ...[
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: _toggleDisplayFilter,
                      style: TextButton.styleFrom(foregroundColor: _teal),
                      child: const Text('Clear Display Filter'),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      );
    }

    final bool hasMore = _products.length < _filteredProducts.length;

    return RefreshIndicator(
      color: _teal,
      onRefresh: () => _loadProducts(),
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 16),
        itemCount: _products.length + (hasMore ? 1 : 0),
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          if (index == _products.length) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: OutlinedButton(
                  onPressed: _loadMore,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _teal,
                    side: const BorderSide(color: _teal),
                  ),
                  child: Text(
                    'Load More (${_products.length}/${_filteredProducts.length})',
                  ),
                ),
              ),
            );
          }

          final product = _products[index];
          return ProductCard(
            product: product,
            onEdit: widget.isAdmin ? () => _openEditProductScreen(product) : null,
            onTap: () async {
              await Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ProductDetailScreen(
                    product: product,
                    repository: _repository,
                    isAdmin: widget.isAdmin,
                  ),
                ),
              );
              if (!mounted) return;
              _allProducts = <Product>[];
              _loadProducts();
            },
          );
        },
      ),
    );
  }
}

class _DisplayFilterChip extends StatelessWidget {
  const _DisplayFilterChip({
    required this.isSelected,
    required this.onTap,
  });

  final bool isSelected;
  final VoidCallback onTap;

  static const Color _accent = Color(0xFFC68A48);
  static const Color _darkText = Color(0xFF202B36);
  static const Color _mutedText = Color(0xFF45535E);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? const Color(0xFFFAF1E6) : Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected ? _accent : const Color(0xFFE8E2D9),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isSelected
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_unchecked_rounded,
                size: 17,
                color: isSelected ? _accent : _mutedText,
              ),
              const SizedBox(width: 7),
              Text(
                'On Display',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? _darkText : _mutedText,
                ),
              ),
              if (isSelected) ...[
                const SizedBox(width: 6),
                const Icon(
                  Icons.close_rounded,
                  size: 16,
                  color: _mutedText,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
