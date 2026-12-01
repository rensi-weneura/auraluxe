/// Product model matching the Sales API schema.
class Product {
  const Product({
    required this.id,
    required this.templateId,
    required this.name,
    required this.defaultCode,
    required this.categName,
    required this.listPrice,
    required this.qtyAvailable,
    required this.description,
    this.image128,
  });

  final int id;
  final int templateId;
  final String name;
  final String defaultCode;
  final String categName;
  final double listPrice;
  final double qtyAvailable;
  final String description;
  final String? image128;

  String get stockStatus {
    if (qtyAvailable > 10) return 'In Stock';
    if (qtyAvailable >= 1) return 'Low Stock';
    return 'Out of Stock';
  }
}

/// Static dummy data for the Products feature.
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
      description:
          'Rich smoky agarwood blended with warm amber and cardamom for long-lasting evening wear.',
    ),
    Product(
      id: 102,
      templateId: 1002,
      name: 'Velvet Rose Mist 50ml',
      defaultCode: 'AL-PRF-002',
      categName: 'All / Saleable / Perfumes',
      listPrice: 1850,
      qtyAvailable: 7,
      description:
          'Light floral body and hair mist infused with Damask rose water and soft white musk.',
    ),
    Product(
      id: 103,
      templateId: 1003,
      name: 'Citrus Amber Cologne 100ml',
      defaultCode: 'AL-PRF-003',
      categName: 'All / Saleable / Perfumes',
      listPrice: 2799,
      qtyAvailable: 0,
      description:
          'Crisp bergamot and mandarin top notes balanced by a smooth golden amber base.',
    ),
    Product(
      id: 104,
      templateId: 1004,
      name: 'Saffron Glow Night Serum 30ml',
      defaultCode: 'AL-SKN-001',
      categName: 'All / Saleable / Skincare',
      listPrice: 1499,
      qtyAvailable: 42,
      description:
          'Lightweight overnight brightening serum formulated with Kashmiri saffron and niacinamide.',
    ),
    Product(
      id: 105,
      templateId: 1005,
      name: 'Hydra Silk Barrier Cream 50g',
      defaultCode: 'AL-SKN-002',
      categName: 'All / Saleable / Skincare',
      listPrice: 1199,
      qtyAvailable: 5,
      description:
          'Ceramide-rich daily moisturizer that locks in hydration and soothes sensitive skin.',
    ),
    Product(
      id: 106,
      templateId: 1006,
      name: 'Botanical Clay Cleanser 120ml',
      defaultCode: 'AL-SKN-003',
      categName: 'All / Saleable / Skincare',
      listPrice: 899,
      qtyAvailable: 19,
      description:
          'Gentle kaolin clay and green tea gel cleanser that removes impurities without drying.',
    ),
    Product(
      id: 107,
      templateId: 1007,
      name: 'Travel Atomizer Matte Teal',
      defaultCode: 'AL-ACC-001',
      categName: 'All / Saleable / Accessories',
      listPrice: 599,
      qtyAvailable: 64,
      description:
          'Refillable 10ml pocket perfume atomizer with a leak-proof anodized aluminum shell.',
    ),
    Product(
      id: 108,
      templateId: 1008,
      name: 'Luxury Gift Box Set',
      defaultCode: 'AL-ACC-002',
      categName: 'All / Saleable / Accessories',
      listPrice: 450,
      qtyAvailable: 0,
      description:
          'Rigid magnetic-closure presentation box finished with satin ribbon and protective insert.',
    ),
  ];
}
