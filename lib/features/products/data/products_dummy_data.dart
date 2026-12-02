import '../models/product_models.dart';

/// Static dummy data for preview use only (used by `products_preview.dart`).
class ProductsDummyData {
  const ProductsDummyData._();

  static const List<String> categories = [
    'All',
    'Perfumes',
    'Skincare',
    'Accessories',
  ];

  static const List<Product> products = [
    Product(
      id: 101,
      templateId: 1001,
      name: 'Aura Oud Eau de Parfum 100ml',
      defaultCode: 'AL-PRF-001',
      categName: 'All / Saleable / Perfumes',
      listPrice: 3499,
      qtyAvailable: 28,
    ),
    Product(
      id: 102,
      templateId: 1002,
      name: 'Velvet Rose Mist 50ml',
      defaultCode: 'AL-PRF-002',
      categName: 'All / Saleable / Perfumes',
      listPrice: 1850,
      qtyAvailable: 7,
    ),
    Product(
      id: 103,
      templateId: 1003,
      name: 'Citrus Amber Cologne 100ml',
      defaultCode: 'AL-PRF-003',
      categName: 'All / Saleable / Perfumes',
      listPrice: 2799,
      qtyAvailable: 0,
    ),
    Product(
      id: 104,
      templateId: 1004,
      name: 'Saffron Glow Night Serum 30ml',
      defaultCode: 'AL-SKN-001',
      categName: 'All / Saleable / Skincare',
      listPrice: 1499,
      qtyAvailable: 42,
    ),
    Product(
      id: 105,
      templateId: 1005,
      name: 'Hydra Silk Barrier Cream 50g',
      defaultCode: 'AL-SKN-002',
      categName: 'All / Saleable / Skincare',
      listPrice: 1199,
      qtyAvailable: 5,
    ),
    Product(
      id: 106,
      templateId: 1006,
      name: 'Botanical Clay Cleanser 120ml',
      defaultCode: 'AL-SKN-003',
      categName: 'All / Saleable / Skincare',
      listPrice: 899,
      qtyAvailable: 19,
    ),
    Product(
      id: 107,
      templateId: 1007,
      name: 'Travel Atomizer Matte Teal',
      defaultCode: 'AL-ACC-001',
      categName: 'All / Saleable / Accessories',
      listPrice: 599,
      qtyAvailable: 64,
    ),
    Product(
      id: 108,
      templateId: 1008,
      name: 'Luxury Gift Box Set',
      defaultCode: 'AL-ACC-002',
      categName: 'All / Saleable / Accessories',
      listPrice: 450,
      qtyAvailable: 0,
    ),
  ];
}
