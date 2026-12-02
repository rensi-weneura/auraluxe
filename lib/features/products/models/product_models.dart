/// Tax entry returned inside `taxes_id` or `supplier_taxes_id`.
class ProductTax {
  const ProductTax({
    required this.id,
    required this.name,
    required this.amount,
    this.priceInclude = false,
    this.companyName,
  });

  factory ProductTax.fromJson(Map<String, dynamic> json) {
    return ProductTax(
      id: _parseInt(json['id']),
      name: _parseNullableString(json['name']) ?? '',
      amount: _parseDouble(json['amount']),
      priceInclude: json['price_include'] == true,
      companyName: _parseNullableString(json['company_name']),
    );
  }

  final int id;
  final String name;
  final double amount;
  final bool priceInclude;
  final String? companyName;
}

/// Allowed Unit of Measure entry returned inside `allowed_uoms`.
class ProductUom {
  const ProductUom({
    required this.id,
    required this.name,
    this.uomType,
    this.ratio = 1.0,
    this.factor = 1.0,
  });

  factory ProductUom.fromJson(Map<String, dynamic> json) {
    return ProductUom(
      id: _parseInt(json['id']),
      name: _parseNullableString(json['name']) ?? '',
      uomType: _parseNullableString(json['uom_type']),
      ratio: _parseDouble(json['ratio'], fallback: 1.0),
      factor: _parseDouble(json['factor'], fallback: 1.0),
    );
  }

  final int id;
  final String name;
  final String? uomType;
  final double ratio;
  final double factor;
}

/// Product list item model matching `GET /api/sales/products`.
class Product {
  const Product({
    required this.id,
    required this.templateId,
    required this.name,
    this.defaultCode,
    this.barcode,
    this.type,
    required this.listPrice,
    this.standardPrice = 0.0,
    this.categId,
    this.categName,
    this.uomName,
    required this.qtyAvailable,
    this.virtualAvailable = 0.0,
    this.freeQty = 0.0,
    this.variantCount = 1,
    this.image128,
    this.imageUrl,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: _parseInt(json['id']),
      templateId: _parseInt(json['template_id']),
      name: _parseNullableString(json['name']) ?? 'Unnamed Product',
      defaultCode: _parseNullableString(json['default_code']),
      barcode: _parseNullableString(json['barcode']),
      type: _parseNullableString(json['type']),
      listPrice: _parseDouble(json['list_price']),
      standardPrice: _parseDouble(json['standard_price']),
      categId: _parseNullableInt(json['categ_id']),
      categName: _parseNullableString(json['categ_name']),
      uomName: _parseNullableString(json['uom_name']),
      qtyAvailable: _parseDouble(json['qty_available']),
      virtualAvailable: _parseDouble(json['virtual_available']),
      freeQty: _parseDouble(json['free_qty']),
      variantCount: _parseInt(json['variant_count'], fallback: 1),
      image128: _parseNullableString(json['image_128']),
      imageUrl: _parseNullableString(json['image_url']),
    );
  }

  final int id;
  final int templateId;
  final String name;
  final String? defaultCode;
  final String? barcode;
  final String? type;
  final double listPrice;
  final double standardPrice;
  final int? categId;
  final String? categName;
  final String? uomName;
  final double qtyAvailable;
  final double virtualAvailable;
  final double freeQty;
  final int variantCount;
  final String? image128;
  final String? imageUrl;

  String get stockStatus {
    if (qtyAvailable > 10) return 'In Stock';
    if (qtyAvailable >= 1) return 'Low Stock';
    return 'Out of Stock';
  }
}

/// Variant entry returned inside [ProductDetail.variants].
class ProductVariant {
  const ProductVariant({
    required this.id,
    required this.name,
    this.defaultCode,
    this.barcode,
    required this.listPrice,
    required this.qtyAvailable,
    this.freeQty = 0.0,
    this.attributes = const <String>[],
  });

  factory ProductVariant.fromJson(Map<String, dynamic> json) {
    final rawAttrs = json['attributes'];
    final attrs = rawAttrs is List
        ? rawAttrs
            .map((e) => _parseNullableString(e))
            .whereType<String>()
            .toList()
        : const <String>[];

    return ProductVariant(
      id: _parseInt(json['id']),
      name: _parseNullableString(json['name']) ?? '',
      defaultCode: _parseNullableString(json['default_code']),
      barcode: _parseNullableString(json['barcode']),
      listPrice: _parseDouble(json['list_price']),
      qtyAvailable: _parseDouble(json['qty_available']),
      freeQty: _parseDouble(json['free_qty']),
      attributes: attrs,
    );
  }

  final int id;
  final String name;
  final String? defaultCode;
  final String? barcode;
  final double listPrice;
  final double qtyAvailable;
  final double freeQty;
  final List<String> attributes;
}

/// Detailed product model matching `GET /api/sales/products/<id>`.
class ProductDetail extends Product {
  const ProductDetail({
    required super.id,
    required super.templateId,
    required super.name,
    super.defaultCode,
    super.barcode,
    super.type,
    required super.listPrice,
    super.standardPrice,
    super.categId,
    super.categName,
    super.uomName,
    required super.qtyAvailable,
    super.virtualAvailable,
    super.freeQty,
    super.variantCount,
    super.image128,
    super.imageUrl,
    this.description,
    this.image1920Url,
    this.taxesId = const <ProductTax>[],
    this.supplierTaxesId = const <ProductTax>[],
    this.allowedUoms = const <ProductUom>[],
    this.variants = const <ProductVariant>[],
  });

  factory ProductDetail.fromJson(Map<String, dynamic> json) {
    final base = Product.fromJson(json);

    return ProductDetail(
      id: base.id,
      templateId: base.templateId,
      name: base.name,
      defaultCode: base.defaultCode,
      barcode: base.barcode,
      type: base.type,
      listPrice: base.listPrice,
      standardPrice: base.standardPrice,
      categId: base.categId,
      categName: base.categName,
      uomName: base.uomName,
      qtyAvailable: base.qtyAvailable,
      virtualAvailable: base.virtualAvailable,
      freeQty: base.freeQty,
      variantCount: base.variantCount,
      image128: base.image128,
      imageUrl: base.imageUrl,
      description: _parseNullableString(json['description']),
      image1920Url: _parseNullableString(json['image_1920_url']),
      taxesId: _parseMapList(json['taxes_id'])
          .map(ProductTax.fromJson)
          .where((t) => t.name.isNotEmpty)
          .toList(),
      supplierTaxesId: _parseMapList(json['supplier_taxes_id'])
          .map(ProductTax.fromJson)
          .where((t) => t.name.isNotEmpty)
          .toList(),
      allowedUoms: _parseMapList(json['allowed_uoms'])
          .map(ProductUom.fromJson)
          .where((u) => u.name.isNotEmpty)
          .toList(),
      variants: _parseMapList(json['variants'])
          .map(ProductVariant.fromJson)
          .toList(),
    );
  }

  final String? description;
  final String? image1920Url;
  final List<ProductTax> taxesId;
  final List<ProductTax> supplierTaxesId;
  final List<ProductUom> allowedUoms;
  final List<ProductVariant> variants;
}

/// Paginated product list response from `GET /api/sales/products`.
class ProductListPage {
  const ProductListPage({
    required this.products,
    required this.totalCount,
    required this.page,
    required this.totalPages,
  });

  factory ProductListPage.fromJson(Map<String, dynamic> json) {
    return ProductListPage(
      products: _parseMapList(json['products']).map(Product.fromJson).toList(),
      totalCount: _parseInt(json['total_count']),
      page: _parseInt(json['page'], fallback: 1),
      totalPages: _parseInt(json['total_pages'], fallback: 1),
    );
  }

  final List<Product> products;
  final int totalCount;
  final int page;
  final int totalPages;
}

/// Product category lookup item from `GET /api/sales/product_categories`.
class ProductCategory {
  const ProductCategory({
    required this.id,
    required this.name,
    this.completeName,
  });

  factory ProductCategory.fromJson(Map<String, dynamic> json) {
    return ProductCategory(
      id: _parseInt(json['id']),
      name: _parseNullableString(json['name']) ?? '',
      completeName: _parseNullableString(json['complete_name']),
    );
  }

  final int id;
  final String name;
  final String? completeName;
}

List<Map<String, dynamic>> _parseMapList(dynamic value) {
  if (value is! List) return const <Map<String, dynamic>>[];
  return value
      .whereType<Map<dynamic, dynamic>>()
      .map((e) => Map<String, dynamic>.from(e))
      .toList();
}

int _parseInt(dynamic value, {int fallback = 0}) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value.trim()) ?? fallback;
  return fallback;
}

int? _parseNullableInt(dynamic value) {
  if (value == null || value is bool) return null;
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value.trim());
  return null;
}

double _parseDouble(dynamic value, {double fallback = 0.0}) {
  if (value is double) return value;
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value.trim()) ?? fallback;
  return fallback;
}

String? _parseNullableString(dynamic value) {
  if (value == null || value is bool) return null;
  final text = value.toString().trim();
  return text.isEmpty ? null : text;
}
