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
    this.isDisplay = false,
    this.displayQty = 0.0,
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
      isDisplay: json['is_display'] == true,
      displayQty: _parseDouble(
        json['display_qty'] ??
            json['display_current_qty'] ??
            json['qty_display'] ??
            json['display_count'],
      ),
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
  final bool isDisplay;
  final double displayQty;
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
    super.isDisplay,
    super.displayQty,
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
      isDisplay: base.isDisplay,
      displayQty: base.displayQty,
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

/// Variant option inside [DisplayWizardData].
class DisplayVariantOption {
  const DisplayVariantOption({
    required this.id,
    required this.name,
    this.uomId,
    this.uomName = '',
    this.tracking = 'none',
    this.isStorable = true,
  });

  factory DisplayVariantOption.fromJson(Map<String, dynamic> json) {
    return DisplayVariantOption(
      id: _parseInt(json['id']),
      name: _parseNullableString(json['name']) ?? '',
      uomId: _parseNullableInt(json['uom_id']),
      uomName: _parseNullableString(json['uom_name']) ?? '',
      tracking: _parseNullableString(json['tracking']) ?? 'none',
      isStorable: json['is_storable'] == true,
    );
  }

  final int id;
  final String name;
  final int? uomId;
  final String uomName;
  final String tracking;
  final bool isStorable;
}

/// Picking type option inside [DisplayWizardData].
class DisplayPickingTypeOption {
  const DisplayPickingTypeOption({required this.id, required this.name});

  factory DisplayPickingTypeOption.fromJson(Map<String, dynamic> json) {
    return DisplayPickingTypeOption(
      id: _parseInt(json['id']),
      name: _parseNullableString(json['name']) ?? '',
    );
  }

  final int id;
  final String name;
}

/// Stock location option inside [DisplayWizardData].
class DisplayLocationOption {
  const DisplayLocationOption({
    required this.id,
    required this.name,
    required this.completeName,
  });

  factory DisplayLocationOption.fromJson(Map<String, dynamic> json) {
    final name = _parseNullableString(json['name']) ?? '';
    return DisplayLocationOption(
      id: _parseInt(json['id']),
      name: name,
      completeName: _parseNullableString(json['complete_name']) ?? name,
    );
  }

  final int id;
  final String name;
  final String completeName;
}

/// Pre-filled wizard data from `GET /api/sales/products/<id>/display`.
class DisplayWizardData {
  const DisplayWizardData({
    required this.productTmplId,
    required this.productId,
    required this.productName,
    required this.productVariantCount,
    required this.isDisplay,
    required this.isStorable,
    required this.canTransfer,
    required this.warning,
    required this.tracking,
    this.uomId,
    required this.uomName,
    required this.quantity,
    required this.companyId,
    this.pickingTypeId,
    required this.pickingTypeName,
    this.locationId,
    required this.locationName,
    this.locationDestId,
    required this.locationDestName,
    required this.availableQty,
    required this.displayCurrentQty,
    this.variants = const <DisplayVariantOption>[],
    this.pickingTypes = const <DisplayPickingTypeOption>[],
    this.locations = const <DisplayLocationOption>[],
  });

  factory DisplayWizardData.fromJson(Map<String, dynamic> json) {
    return DisplayWizardData(
      productTmplId: _parseInt(json['product_tmpl_id']),
      productId: _parseInt(json['product_id']),
      productName: _parseNullableString(json['product_name']) ?? '',
      productVariantCount: _parseInt(
        json['product_variant_count'],
        fallback: 1,
      ),
      isDisplay: json['is_display'] == true,
      isStorable: json['is_storable'] == true,
      canTransfer: json['can_transfer'] == true,
      warning: _parseNullableString(json['warning']) ?? '',
      tracking: _parseNullableString(json['tracking']) ?? 'none',
      uomId: _parseNullableInt(json['uom_id']),
      uomName: _parseNullableString(json['uom_name']) ?? '',
      quantity: _parseDouble(json['quantity'], fallback: 1.0),
      companyId: _parseInt(json['company_id']),
      pickingTypeId: _parseNullableInt(json['picking_type_id']),
      pickingTypeName: _parseNullableString(json['picking_type_name']) ?? '',
      locationId: _parseNullableInt(json['location_id']),
      locationName: _parseNullableString(json['location_name']) ?? '',
      locationDestId: _parseNullableInt(json['location_dest_id']),
      locationDestName: _parseNullableString(json['location_dest_name']) ?? '',
      availableQty: _parseDouble(json['available_qty']),
      displayCurrentQty: _parseDouble(json['display_current_qty']),
      variants: _parseMapList(json['variants'])
          .map(DisplayVariantOption.fromJson)
          .where((v) => v.id > 0)
          .toList(),
      pickingTypes: _parseMapList(json['picking_types'])
          .map(DisplayPickingTypeOption.fromJson)
          .where((pt) => pt.id > 0)
          .toList(),
      locations: _parseMapList(json['locations'])
          .map(DisplayLocationOption.fromJson)
          .where((loc) => loc.id > 0)
          .toList(),
    );
  }

  final int productTmplId;
  final int productId;
  final String productName;
  final int productVariantCount;
  final bool isDisplay;
  final bool isStorable;
  final bool canTransfer;
  final String warning;
  final String tracking;
  final int? uomId;
  final String uomName;
  final double quantity;
  final int companyId;
  final int? pickingTypeId;
  final String pickingTypeName;
  final int? locationId;
  final String locationName;
  final int? locationDestId;
  final String locationDestName;
  final double availableQty;
  final double displayCurrentQty;
  final List<DisplayVariantOption> variants;
  final List<DisplayPickingTypeOption> pickingTypes;
  final List<DisplayLocationOption> locations;
}

/// Response from `POST /api/sales/products/<id>/display`.
class DisplaySaveResult {
  const DisplaySaveResult({this.product, this.requiresLotSerial = false});

  factory DisplaySaveResult.fromJson(Map<String, dynamic> json) {
    final rawProduct = json['product'];
    return DisplaySaveResult(
      product: rawProduct is Map
          ? ProductDetail.fromJson(Map<String, dynamic>.from(rawProduct))
          : null,
      requiresLotSerial: json['requires_lot_serial'] == true,
    );
  }

  final ProductDetail? product;
  final bool requiresLotSerial;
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
