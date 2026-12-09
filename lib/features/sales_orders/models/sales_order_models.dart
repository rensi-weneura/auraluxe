import '../../../core/network/api_exceptions.dart';
import 'lookup_models.dart';

/// Customer model aligned with Odoo `res.partner` (`/api/sales/customers`).
class Customer {
  const Customer({
    required this.id,
    required this.name,
    this.email = '',
    this.phone = '',
    this.mobile = '',
    this.company = '',
    this.city = '',
    this.stateName = '',
    this.countryName = '',
    this.isCompany = false,
  });

  factory Customer.fromJson(Map<String, dynamic> json) {
    return Customer(
      id: ApiJson.asInt(json['id']),
      name: ApiJson.asString(json['name'], fallback: 'Unknown Customer'),
      email: ApiJson.asString(json['email']),
      phone: ApiJson.asString(json['phone']),
      mobile: ApiJson.asString(json['mobile']),
      company: ApiJson.asString(json['company_name']),
      city: ApiJson.asString(json['city']),
      stateName: ApiJson.asString(json['state_name']),
      countryName: ApiJson.asString(json['country_name']),
      isCompany: ApiJson.asBool(json['is_company']),
    );
  }

  final int id;
  final String name;
  final String email;
  final String phone;
  final String mobile;
  final String company;
  final String city;
  final String stateName;
  final String countryName;
  final bool isCompany;

  String get subtitle {
    final List<String> parts = <String>[];
    if (company.isNotEmpty && company != name) {
      parts.add(company);
    }
    if (email.isNotEmpty) {
      parts.add(email);
    }
    final String contactNumber = phone.isNotEmpty ? phone : mobile;
    if (contactNumber.isNotEmpty) {
      parts.add(contactNumber);
    } else if (city.isNotEmpty && email.isEmpty) {
      parts.add(city);
    }
    return parts.join(' • ');
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Customer && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}

/// Product model aligned with Odoo `product.product` / `product.template`.
class Product {
  const Product({
    required this.id,
    this.templateId = 0,
    required this.name,
    required this.sku,
    this.barcode = '',
    this.type = 'consu',
    this.defaultUomId,
    required this.defaultUom,
    required this.unitPrice,
    this.costPrice = 0.0,
    this.categoryId,
    this.categoryName = '',
    this.qtyAvailable = 0.0,
    this.virtualAvailable = 0.0,
    this.freeQty = 0.0,
    this.isDisplay = false,
    this.displayQty = 0.0,
    this.variantCount = 1,
    this.description = '',
    this.allowedUoms = const <UomOption>[],
    this.taxes = const <TaxOption>[],
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    final int variantId = ApiJson.asInt(
      json['default_product_id'],
      fallback: ApiJson.asInt(json['id']),
    );
    final int tmplId = ApiJson.asInt(
      json['template_id'],
      fallback: ApiJson.asInt(json['id']),
    );

    final List<UomOption> uoms = ApiJson.asList(json['allowed_uoms'])
        .map((dynamic item) => UomOption.fromJson(ApiJson.asMap(item)))
        .where((UomOption u) => u.id > 0)
        .toList();

    final List<TaxOption> taxesList = ApiJson.asList(json['taxes_id'])
        .map((dynamic item) => TaxOption.fromJson(ApiJson.asMap(item)))
        .where((TaxOption t) => t.id > 0)
        .toList();

    return Product(
      id: variantId,
      templateId: tmplId,
      name: ApiJson.asString(json['name'], fallback: 'Unnamed Product'),
      sku: ApiJson.asString(json['default_code']),
      barcode: ApiJson.asString(json['barcode']),
      type: ApiJson.asString(json['type'], fallback: 'consu'),
      defaultUomId: ApiJson.asNullableInt(json['uom_id']),
      defaultUom: ApiJson.asString(json['uom_name'], fallback: 'Units'),
      unitPrice: ApiJson.asDouble(json['list_price']),
      costPrice: ApiJson.asDouble(json['standard_price']),
      categoryId: ApiJson.asNullableInt(json['categ_id']),
      categoryName: ApiJson.asString(json['categ_name']),
      qtyAvailable: ApiJson.asDouble(json['qty_available']),
      virtualAvailable: ApiJson.asDouble(json['virtual_available']),
      freeQty: ApiJson.asDouble(json['free_qty']),
      isDisplay: ApiJson.asBool(json['is_display']),
      displayQty: ApiJson.asDouble(
        json['display_qty'] ??
            json['display_current_qty'] ??
            json['qty_display'] ??
            json['display_count'],
      ),
      variantCount: ApiJson.asInt(json['variant_count'], fallback: 1),
      description: ApiJson.asString(json['description']),
      allowedUoms: uoms,
      taxes: taxesList,
    );
  }

  final int id;
  final int templateId;
  final String name;
  final String sku;
  final String barcode;
  final String type;
  final int? defaultUomId;
  final String defaultUom;
  final double unitPrice;
  final double costPrice;
  final int? categoryId;
  final String categoryName;
  final double qtyAvailable;
  final double virtualAvailable;
  final double freeQty;
  final bool isDisplay;
  final double displayQty;
  final int variantCount;

  /// Non-display warehouse stock available for sale.
  double get availableWarehouseQty =>
      (qtyAvailable - displayQty).clamp(0.0, double.infinity);
  final String description;
  final List<UomOption> allowedUoms;
  final List<TaxOption> taxes;

  String get displayLabel => sku.isNotEmpty ? '$name ($sku)' : name;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Product && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}

/// Sales order workflow status mapped from Odoo `sale.order.state`.
enum SalesOrderStatus {
  draft,
  sent,
  confirmed,
  cancelled;

  static SalesOrderStatus fromOdooState(String rawState) {
    switch (rawState.trim().toLowerCase()) {
      case 'sale':
      case 'done':
        return SalesOrderStatus.confirmed;
      case 'sent':
        return SalesOrderStatus.sent;
      case 'cancel':
      case 'canceled':
      case 'cancelled':
        return SalesOrderStatus.cancelled;
      case 'draft':
      default:
        return SalesOrderStatus.draft;
    }
  }

  String get label {
    switch (this) {
      case SalesOrderStatus.draft:
        return 'Draft';
      case SalesOrderStatus.sent:
        return 'Sent';
      case SalesOrderStatus.confirmed:
        return 'Confirmed';
      case SalesOrderStatus.cancelled:
        return 'Cancelled';
    }
  }
}

/// Filter options shown on the Sales Orders list screen.
enum SalesOrderFilter {
  all,
  draft,
  confirmed,
  cancelled;

  String get label {
    switch (this) {
      case SalesOrderFilter.all:
        return 'All Orders';
      case SalesOrderFilter.draft:
        return 'Draft';
      case SalesOrderFilter.confirmed:
        return 'Confirmed';
      case SalesOrderFilter.cancelled:
        return 'Cancelled';
    }
  }

  String get apiStateParam {
    switch (this) {
      case SalesOrderFilter.all:
        return 'all';
      case SalesOrderFilter.draft:
        return 'quotation';
      case SalesOrderFilter.confirmed:
        return 'order';
      case SalesOrderFilter.cancelled:
        return 'cancel';
    }
  }
}

/// Single product line within a sales order (`sale.order.line`).
class SalesOrderLine {
  const SalesOrderLine({
    this.id,
    required this.product,
    required this.quantity,
    this.unitOfMeasureId,
    required this.unitOfMeasure,
    required this.unitPrice,
    this.discountPercent = 0,
    this.taxIds = const <int>[],
    this.taxes = const <TaxOption>[],
    this.backendSubtotal,
    this.backendTotal,
  });

  factory SalesOrderLine.fromJson(Map<String, dynamic> json) {
    final int productId = ApiJson.asInt(json['product_id']);
    final String productName = ApiJson.asString(
      json['product_name'],
      fallback: ApiJson.asString(json['name'], fallback: 'Product'),
    );
    final String productCode = ApiJson.asString(json['product_code']);
    final int? uomId = ApiJson.asNullableInt(json['product_uom_id']);
    final String uomName = ApiJson.asString(
      json['product_uom_name'],
      fallback: 'Units',
    );
    final double unitPrice = ApiJson.asDouble(json['price_unit']);

    final List<TaxOption> lineTaxes = ApiJson.asList(json['tax_ids'])
        .map((dynamic item) {
          if (item is Map) {
            return TaxOption.fromJson(ApiJson.asMap(item));
          }
          final int taxId = ApiJson.asInt(item);
          return TaxOption(id: taxId, name: 'Tax #$taxId', amount: 0);
        })
        .where((TaxOption t) => t.id > 0)
        .toList();

    return SalesOrderLine(
      id: ApiJson.asNullableInt(json['id']),
      product: Product(
        id: productId,
        templateId: productId,
        name: productName,
        sku: productCode,
        type: ApiJson.asString(json['product_type'], fallback: 'consu'),
        defaultUomId: uomId,
        defaultUom: uomName,
        unitPrice: unitPrice,
        qtyAvailable: ApiJson.asDouble(json['qty_available']),
        freeQty: ApiJson.asDouble(json['free_qty']),
        taxes: lineTaxes,
      ),
      quantity: ApiJson.asDouble(json['product_uom_qty'], fallback: 1.0),
      unitOfMeasureId: uomId,
      unitOfMeasure: uomName,
      unitPrice: unitPrice,
      discountPercent: ApiJson.asDouble(json['discount']),
      taxIds: lineTaxes.map((TaxOption t) => t.id).toList(),
      taxes: lineTaxes,
      backendSubtotal: json['price_subtotal'] != null
          ? ApiJson.asDouble(json['price_subtotal'])
          : null,
      backendTotal: json['price_total'] != null
          ? ApiJson.asDouble(json['price_total'])
          : null,
    );
  }

  final int? id;
  final Product product;
  final double quantity;
  final int? unitOfMeasureId;
  final String unitOfMeasure;
  final double unitPrice;
  final double discountPercent;
  final List<int> taxIds;
  final List<TaxOption> taxes;
  final double? backendSubtotal;
  final double? backendTotal;

  double get grossAmount => quantity * unitPrice;

  double get discountAmount => grossAmount * (discountPercent / 100.0);

  double get subtotal => grossAmount - discountAmount;

  Map<String, dynamic> toApiPayload({bool includeLineId = false}) {
    final List<int> effectiveTaxIds = taxIds.isNotEmpty
        ? taxIds
        : product.taxes.map((TaxOption t) => t.id).toList();
    final int? effectiveUomId = unitOfMeasureId ?? product.defaultUomId;

    return <String, dynamic>{
      if (includeLineId && id != null) 'id': id,
      'product_id': product.id,
      'name': product.name,
      'product_uom_qty': quantity,
      'price_unit': unitPrice,
      'discount': discountPercent,
      if (effectiveUomId != null && effectiveUomId > 0)
        'product_uom_id': effectiveUomId,
      if (effectiveTaxIds.isNotEmpty) 'tax_ids': effectiveTaxIds,
    };
  }

  SalesOrderLine copyWith({
    int? id,
    Product? product,
    double? quantity,
    int? unitOfMeasureId,
    String? unitOfMeasure,
    double? unitPrice,
    double? discountPercent,
    List<int>? taxIds,
    List<TaxOption>? taxes,
    double? backendSubtotal,
    double? backendTotal,
  }) {
    return SalesOrderLine(
      id: id ?? this.id,
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
      unitOfMeasureId: unitOfMeasureId ?? this.unitOfMeasureId,
      unitOfMeasure: unitOfMeasure ?? this.unitOfMeasure,
      unitPrice: unitPrice ?? this.unitPrice,
      discountPercent: discountPercent ?? this.discountPercent,
      taxIds: taxIds ?? this.taxIds,
      taxes: taxes ?? this.taxes,
      backendSubtotal: backendSubtotal ?? this.backendSubtotal,
      backendTotal: backendTotal ?? this.backendTotal,
    );
  }
}

/// Sales order aggregate aligned with Odoo `sale.order`.
class SalesOrder {
  const SalesOrder({
    required this.id,
    required this.orderNumber,
    required this.customer,
    required this.orderDate,
    this.validityDate,
    required this.status,
    this.rawState = 'draft',
    this.displayState = 'Quotation',
    required this.lines,
    this.linesCount = 0,
    this.amountUntaxed = 0.0,
    this.amountTax = 0.0,
    this.backendTotalAmount = 0.0,
    this.currencySymbol = '₹',
    this.notes = '',
    this.paymentTermId,
    this.paymentTermName = '',
    this.pricelistId,
    this.pricelistName = '',
    this.userId,
    this.userName = '',
  });

  factory SalesOrder.fromJson(Map<String, dynamic> json) {
    final String stateStr = ApiJson.asString(json['state'], fallback: 'draft');
    final List<SalesOrderLine> parsedLines = ApiJson.asList(json['order_lines'])
        .map((dynamic item) => SalesOrderLine.fromJson(ApiJson.asMap(item)))
        .toList();

    final Customer partner = Customer(
      id: ApiJson.asInt(json['partner_id']),
      name: ApiJson.asString(
        json['partner_name'],
        fallback: 'Unknown Customer',
      ),
      email: ApiJson.asString(json['partner_email']),
      phone: ApiJson.asString(json['partner_phone']),
    );

    final int parsedLinesCount = ApiJson.asInt(
      json['lines_count'],
      fallback: parsedLines.length,
    );

    return SalesOrder(
      id: ApiJson.asInt(json['id']),
      orderNumber: ApiJson.asString(json['name']),
      customer: partner,
      orderDate: ApiJson.asDateTime(json['date_order']),
      validityDate: ApiJson.asString(json['validity_date']).isNotEmpty
          ? ApiJson.asDateTime(json['validity_date'])
          : null,
      status: SalesOrderStatus.fromOdooState(stateStr),
      rawState: stateStr,
      displayState: ApiJson.asString(
        json['display_state'],
        fallback: SalesOrderStatus.fromOdooState(stateStr).label,
      ),
      lines: parsedLines,
      linesCount: parsedLinesCount,
      amountUntaxed: ApiJson.asDouble(json['amount_untaxed']),
      amountTax: ApiJson.asDouble(json['amount_tax']),
      backendTotalAmount: ApiJson.asDouble(json['amount_total']),
      currencySymbol: ApiJson.asString(json['currency_symbol'], fallback: '₹'),
      notes: ApiJson.asString(json['note']),
      paymentTermId: ApiJson.asNullableInt(json['payment_term_id']),
      paymentTermName: ApiJson.asString(json['payment_term_name']),
      pricelistId: ApiJson.asNullableInt(json['pricelist_id']),
      pricelistName: ApiJson.asString(json['pricelist_name']),
      userId: ApiJson.asNullableInt(json['user_id'] ?? json['create_uid']),
      userName: _parseCreatedByName(json),
    );
  }

  final int id;
  final String orderNumber;
  final Customer customer;
  final DateTime orderDate;
  final DateTime? validityDate;
  final SalesOrderStatus status;
  final String rawState;
  final String displayState;
  final List<SalesOrderLine> lines;
  final int linesCount;
  final double amountUntaxed;
  final double amountTax;
  final double backendTotalAmount;
  final String currencySymbol;
  final String notes;
  final int? paymentTermId;
  final String paymentTermName;
  final int? pricelistId;
  final String pricelistName;
  final int? userId;
  final String userName;

  int get effectiveItemCount => lines.isNotEmpty ? lines.length : linesCount;

  double get subtotal => lines.isNotEmpty
      ? lines.fold(
          0.0,
          (double sum, SalesOrderLine line) => sum + line.grossAmount,
        )
      : amountUntaxed;

  double get totalDiscount => lines.fold(
        0.0,
        (double sum, SalesOrderLine line) => sum + line.discountAmount,
      );

  double get totalAmount {
    if (backendTotalAmount > 0 && lines.isEmpty) {
      return backendTotalAmount;
    }
    if (lines.isEmpty) {
      return backendTotalAmount;
    }
    if (backendTotalAmount > 0 && amountTax > 0) {
      return backendTotalAmount;
    }
    return lines.fold(
      0.0,
      (double sum, SalesOrderLine line) => sum + line.subtotal,
    );
  }

  SalesOrder copyWith({
    int? id,
    String? orderNumber,
    Customer? customer,
    DateTime? orderDate,
    DateTime? validityDate,
    SalesOrderStatus? status,
    String? rawState,
    String? displayState,
    List<SalesOrderLine>? lines,
    int? linesCount,
    double? amountUntaxed,
    double? amountTax,
    double? backendTotalAmount,
    String? currencySymbol,
    String? notes,
    int? paymentTermId,
    String? paymentTermName,
    int? pricelistId,
    String? pricelistName,
    int? userId,
    String? userName,
  }) {
    return SalesOrder(
      id: id ?? this.id,
      orderNumber: orderNumber ?? this.orderNumber,
      customer: customer ?? this.customer,
      orderDate: orderDate ?? this.orderDate,
      validityDate: validityDate ?? this.validityDate,
      status: status ?? this.status,
      rawState: rawState ?? this.rawState,
      displayState: displayState ?? this.displayState,
      lines: lines ?? this.lines,
      linesCount: linesCount ?? this.linesCount,
      amountUntaxed: amountUntaxed ?? this.amountUntaxed,
      amountTax: amountTax ?? this.amountTax,
      backendTotalAmount: backendTotalAmount ?? this.backendTotalAmount,
      currencySymbol: currencySymbol ?? this.currencySymbol,
      notes: notes ?? this.notes,
      paymentTermId: paymentTermId ?? this.paymentTermId,
      paymentTermName: paymentTermName ?? this.paymentTermName,
      pricelistId: pricelistId ?? this.pricelistId,
      pricelistName: pricelistName ?? this.pricelistName,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
    );
  }
}

String _parseCreatedByName(Map<String, dynamic> json) {
  final List<dynamic> candidates = <dynamic>[
    json['created_by_name'],
    json['create_user_name'],
    json['user_name'],
    json['created_by'],
  ];
  for (final dynamic candidate in candidates) {
    if (candidate is Map) {
      final String nested = ApiJson.asString(candidate['name']);
      if (nested.isNotEmpty) {
        return nested;
      }
    } else {
      final String value = ApiJson.asString(candidate);
      if (value.isNotEmpty) {
        return value;
      }
    }
  }
  return '';
}
