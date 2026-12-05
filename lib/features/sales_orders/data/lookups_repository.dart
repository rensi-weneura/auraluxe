import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/network/api_exceptions.dart';
import '../../auth/models/auth_models.dart';
import '../models/lookup_models.dart';

/// Repository for fetching Units of Measure, Taxes, Payment Terms, Pricelists,
/// Salespersons, Companies, and Currencies from the Odoo 19 REST API.
class LookupsRepository {
  LookupsRepository({required this._apiClient});

  final ApiClient _apiClient;
  SalesLookupsBundle? _cachedBundle;
  int? _cachedCompanyId;

  Future<List<UomOption>> fetchUoms() async {
    final dynamic data = await _apiClient.get(ApiEndpoints.uoms);
    return ApiJson.asList(data)
        .map((dynamic item) => UomOption.fromJson(ApiJson.asMap(item)))
        .where((UomOption u) => u.id > 0)
        .toList();
  }

  Future<List<TaxOption>> fetchTaxes({String typeTaxUse = 'sale'}) async {
    final dynamic data = await _apiClient.get(
      ApiEndpoints.taxes,
      queryParameters: <String, String>{'type_tax_use': typeTaxUse},
    );
    return ApiJson.asList(data)
        .map((dynamic item) => TaxOption.fromJson(ApiJson.asMap(item)))
        .where((TaxOption t) => t.id > 0)
        .toList();
  }

  Future<List<PaymentTermOption>> fetchPaymentTerms() async {
    final dynamic data = await _apiClient.get(ApiEndpoints.paymentTerms);
    return ApiJson.asList(data)
        .map((dynamic item) => PaymentTermOption.fromJson(ApiJson.asMap(item)))
        .where((PaymentTermOption p) => p.id > 0)
        .toList();
  }

  Future<List<PricelistOption>> fetchPricelists() async {
    final dynamic data = await _apiClient.get(ApiEndpoints.pricelists);
    return ApiJson.asList(data)
        .map((dynamic item) => PricelistOption.fromJson(ApiJson.asMap(item)))
        .where((PricelistOption p) => p.id > 0)
        .toList();
  }

  Future<List<SalespersonOption>> fetchSalespersons() async {
    final dynamic data = await _apiClient.get(ApiEndpoints.salespersons);
    return ApiJson.asList(data)
        .map((dynamic item) => SalespersonOption.fromJson(ApiJson.asMap(item)))
        .where((SalespersonOption s) => s.id > 0)
        .toList();
  }

  Future<List<AllowedCompany>> fetchCompanies() async {
    final dynamic data = await _apiClient.get(ApiEndpoints.companies);
    return ApiJson.asList(data)
        .map((dynamic item) => AllowedCompany.fromJson(ApiJson.asMap(item)))
        .where((AllowedCompany c) => c.id > 0)
        .toList();
  }

  Future<List<CurrencyOption>> fetchCurrencies() async {
    final dynamic data = await _apiClient.get(ApiEndpoints.currencies);
    return ApiJson.asList(data)
        .map((dynamic item) => CurrencyOption.fromJson(ApiJson.asMap(item)))
        .where((CurrencyOption c) => c.id > 0)
        .toList();
  }

  Future<SalesLookupsBundle> fetchAllLookups({bool forceRefresh = false}) async {
    final int? activeCompanyId = _apiClient.authContext?.companyId;
    if (!forceRefresh &&
        _cachedBundle != null &&
        _cachedCompanyId == activeCompanyId) {
      return _cachedBundle!;
    }

    final List<dynamic> results = await Future.wait<dynamic>(<Future<dynamic>>[
      fetchUoms(),
      fetchTaxes(),
      fetchPaymentTerms(),
      fetchPricelists(),
      fetchSalespersons(),
      fetchCompanies(),
      fetchCurrencies(),
    ]);

    final SalesLookupsBundle bundle = SalesLookupsBundle(
      uoms: results[0] as List<UomOption>,
      taxes: results[1] as List<TaxOption>,
      paymentTerms: results[2] as List<PaymentTermOption>,
      pricelists: results[3] as List<PricelistOption>,
      salespersons: results[4] as List<SalespersonOption>,
      companies: results[5] as List<AllowedCompany>,
      currencies: results[6] as List<CurrencyOption>,
    );

    _cachedBundle = bundle;
    _cachedCompanyId = activeCompanyId;
    return bundle;
  }

  void clearCache() {
    _cachedBundle = null;
    _cachedCompanyId = null;
  }
}
