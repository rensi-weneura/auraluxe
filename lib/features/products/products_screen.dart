import 'package:material_ui/material_ui.dart';

import 'data/products_dummy_data.dart';
import 'product_detail_screen.dart';
import 'widgets/category_chips.dart';
import 'widgets/product_card.dart';
import 'widgets/product_search_bar.dart';

/// Screen displaying the searchable and filterable product catalog.
class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  static const Color _backgroundColor = Color(0xFFF5F7F8);
  static const Color _darkText = Color(0xFF202B36);
  static const Color _mutedText = Color(0xFF64748B);

  String _searchQuery = '';
  String _selectedCategory = ProductsDummyData.categories.first;

  List<Product> get _filteredProducts {
    final query = _searchQuery.trim().toLowerCase();
    return ProductsDummyData.products.where((product) {
      final matchesSearch =
          query.isEmpty || product.name.toLowerCase().contains(query);
      final categoryTail = product.categName.split('/').last.trim();
      final matchesCategory =
          _selectedCategory == 'All' || categoryTail == _selectedCategory;
      return matchesSearch && matchesCategory;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final products = _filteredProducts;

    return Scaffold(
      backgroundColor: _backgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Products',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: _darkText,
                ),
              ),
              const SizedBox(height: 16),
              ProductSearchBar(
                onChanged: (value) => setState(() => _searchQuery = value),
              ),
              const SizedBox(height: 12),
              CategoryChips(
                categories: ProductsDummyData.categories,
                selectedCategory: _selectedCategory,
                onSelected: (category) =>
                    setState(() => _selectedCategory = category),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: products.isEmpty
                    ? const Center(
                        child: Text(
                          'No products match your filter.',
                          style: TextStyle(fontSize: 14, color: _mutedText),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.only(bottom: 16),
                        itemCount: products.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final product = products[index];
                          return ProductCard(
                            product: product,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) =>
                                      ProductDetailScreen(product: product),
                                ),
                              );
                            },
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
