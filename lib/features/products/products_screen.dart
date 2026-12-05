import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/network/api_exceptions.dart';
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
    this.onLogout,
  });

  final ProductsRepository? repository;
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

  late final ProductsRepository _repository;
  Timer? _searchDebounce;

  String _searchQuery = '';
  String _selectedCategory = _allCategoryLabel;
  List<ProductCategory> _categories = const <ProductCategory>[];
  List<Product> _allProducts = const <Product>[];
  List<Product> _products = const <Product>[];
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

  List<Product> _filterLocally(List<Product> source, String query, int? categId) {
    final lowerQuery = query.toLowerCase();
    return source.where((product) {
      if (categId != null && product.categId != categId) return false;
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

      setState(() {
        _products = _filterLocally(source, query, categId);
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
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      _loadProducts();
    });
  }

  void _onCategorySelected(String category) {
    if (_selectedCategory == category) return;
    setState(() {
      _selectedCategory = category;
    });
    _loadProducts(showLoader: true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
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
              const SizedBox(height: 16),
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
          children: const [
            SizedBox(height: 120),
            Center(
              child: Text(
                'No products found',
                style: TextStyle(
                  fontSize: 14,
                  color: _mutedText,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: _teal,
      onRefresh: () => _loadProducts(),
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 16),
        itemCount: _products.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final product = _products[index];
          return ProductCard(
            product: product,
            onTap: () async {
              await Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ProductDetailScreen(product: product),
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
