import '../../../core/network/api_exceptions.dart';
import '../../auth/models/auth_models.dart';

/// Unit of Measure lookup item returned by `GET /api/sales/uoms`.
class UomOption {
  const UomOption({
    required this.id,
    required this.name,
    this.factor = 1.0,
    this.factorInv = 1.0,
    this.ratio = 1.0,
    this.uomType = 'reference',
    this.categoryId,
  });

  factory UomOption.fromJson(Map<String, dynamic> json) {
    return UomOption(
      id: ApiJson.asInt(json['id']),
      name: ApiJson.asString(json['name'], fallback: 'Units'),
      factor: ApiJson.asDouble(json['factor'], fallback: 1.0),
      factorInv: ApiJson.asDouble(json['factor_inv'], fallback: 1.0),
      ratio: ApiJson.asDouble(json['ratio'], fallback: 1.0),
      uomType: ApiJson.asString(json['uom_type'], fallback: 'reference'),
      categoryId: ApiJson.asNullableInt(json['category_id']),
    );
  }

  final int id;
  final String name;
  final double factor;
  final double factorInv;
  final double ratio;
  final String uomType;
  final int? categoryId;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UomOption && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}

/// Tax lookup item returned by `GET /api/sales/taxes`.
class TaxOption {
  const TaxOption({
    required this.id,
    required this.name,
    required this.amount,
    this.amountType = 'percent',
    this.typeTaxUse = 'sale',
    this.companyId,
    this.companyName = '',
  });

  factory TaxOption.fromJson(Map<String, dynamic> json) {
    return TaxOption(
      id: ApiJson.asInt(json['id']),
      name: ApiJson.asString(json['name']),
      amount: ApiJson.asDouble(json['amount']),
      amountType: ApiJson.asString(json['amount_type'], fallback: 'percent'),
      typeTaxUse: ApiJson.asString(json['type_tax_use'], fallback: 'sale'),
      companyId: ApiJson.asNullableInt(json['company_id']),
      companyName: ApiJson.asString(json['company_name']),
    );
  }

  final int id;
  final String name;
  final double amount;
  final String amountType;
  final String typeTaxUse;
  final int? companyId;
  final String companyName;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TaxOption && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}

/// Payment term lookup item returned by `GET /api/sales/payment_terms`.
class PaymentTermOption {
  const PaymentTermOption({
    required this.id,
    required this.name,
  });

  factory PaymentTermOption.fromJson(Map<String, dynamic> json) {
    return PaymentTermOption(
      id: ApiJson.asInt(json['id']),
      name: ApiJson.asString(json['name']),
    );
  }

  final int id;
  final String name;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PaymentTermOption &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}

/// Pricelist lookup item returned by `GET /api/sales/pricelists`.
class PricelistOption {
  const PricelistOption({
    required this.id,
    required this.name,
    this.currencyId,
  });

  factory PricelistOption.fromJson(Map<String, dynamic> json) {
    return PricelistOption(
      id: ApiJson.asInt(json['id']),
      name: ApiJson.asString(json['name']),
      currencyId: ApiJson.asNullableInt(json['currency_id']),
    );
  }

  final int id;
  final String name;
  final int? currencyId;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PricelistOption &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}

/// Salesperson lookup item returned by `GET /api/sales/salespersons`.
class SalespersonOption {
  const SalespersonOption({
    required this.id,
    required this.name,
    this.email = '',
  });

  factory SalespersonOption.fromJson(Map<String, dynamic> json) {
    return SalespersonOption(
      id: ApiJson.asInt(json['id']),
      name: ApiJson.asString(json['name']),
      email: ApiJson.asString(json['email']),
    );
  }

  final int id;
  final String name;
  final String email;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SalespersonOption &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}

/// Currency lookup item returned by `GET /api/sales/currencies`.
class CurrencyOption {
  const CurrencyOption({
    required this.id,
    required this.name,
    required this.symbol,
  });

  factory CurrencyOption.fromJson(Map<String, dynamic> json) {
    return CurrencyOption(
      id: ApiJson.asInt(json['id']),
      name: ApiJson.asString(json['name']),
      symbol: ApiJson.asString(json['symbol'], fallback: '₹'),
    );
  }

  final int id;
  final String name;
  final String symbol;
}

/// Aggregated metadata lookups fetched from `/api/sales/*` lookup endpoints.
class SalesLookupsBundle {
  const SalesLookupsBundle({
    this.uoms = const <UomOption>[],
    this.taxes = const <TaxOption>[],
    this.paymentTerms = const <PaymentTermOption>[],
    this.pricelists = const <PricelistOption>[],
    this.salespersons = const <SalespersonOption>[],
    this.companies = const <AllowedCompany>[],
    this.currencies = const <CurrencyOption>[],
  });

  final List<UomOption> uoms;
  final List<TaxOption> taxes;
  final List<PaymentTermOption> paymentTerms;
  final List<PricelistOption> pricelists;
  final List<SalespersonOption> salespersons;
  final List<AllowedCompany> companies;
  final List<CurrencyOption> currencies;
}
