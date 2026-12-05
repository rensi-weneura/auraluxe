import 'package:material_ui/material_ui.dart';

import '../../core/network/api_exceptions.dart';
import 'data/sales_order_repository.dart';
import 'models/lookup_models.dart';
import 'models/sales_order_models.dart';
import 'theme/sales_order_theme.dart';
import 'widgets/barcode_scanner_screen.dart';
import 'widgets/create_customer_dialog.dart';
import 'widgets/order_line_card.dart';
import 'widgets/order_status_badge.dart';
import 'widgets/product_line_bottom_sheet.dart';
import 'widgets/searchable_customer_field.dart';

/// Create or edit a sales order connected to Odoo 19 Sales REST API.
class SalesOrderFormScreen extends StatefulWidget {
  const SalesOrderFormScreen({
    super.key,
    required this.repository,
    this.existingOrder,
    this.currencySymbol = '₹',
    this.defaultSalespersonId,
    this.defaultSalespersonName,
  });

  final SalesOrderRepository repository;
  final SalesOrder? existingOrder;
  final String currencySymbol;
  final int? defaultSalespersonId;
  final String? defaultSalespersonName;

  @override
  State<SalesOrderFormScreen> createState() => _SalesOrderFormScreenState();
}

class _SalesOrderFormScreenState extends State<SalesOrderFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final GlobalKey<FormFieldState<Customer>> _customerFieldKey =
      GlobalKey<FormFieldState<Customer>>();
  final TextEditingController _notesController = TextEditingController();

  List<Customer> _customers = <Customer>[];
  List<Product> _products = <Product>[];
  SalesLookupsBundle _lookups = const SalesLookupsBundle();
  late List<SalesOrderLine> _lines;

  Customer? _selectedCustomer;
  late DateTime _orderDate;
  late SalesOrderStatus _status;
  int? _paymentTermId;
  int? _pricelistId;
  int? _salespersonId;
  String _salespersonName = '';

  bool _isLoadingFormData = true;
  bool _isSaving = false;
  bool _isLineSheetOpen = false;
  String? _loadError;
  String? _saveError;
  String? _linesError;

  bool get _isEditing => widget.existingOrder != null;

  String get _currency =>
      widget.existingOrder?.currencySymbol ?? widget.currencySymbol;

  @override
  void initState() {
    super.initState();
    final SalesOrder? existing = widget.existingOrder;
    final int? fallbackSalespersonId =
        (widget.defaultSalespersonId != null &&
            widget.defaultSalespersonId! > 0)
        ? widget.defaultSalespersonId
        : widget.repository.currentUserId;
    final String fallbackSalespersonName =
        (widget.defaultSalespersonName ??
                widget.repository.currentUserName ??
                '')
            .trim();

    if (existing != null) {
      _selectedCustomer = existing.customer;
      _orderDate = existing.orderDate;
      _status = existing.status;
      _paymentTermId = existing.paymentTermId;
      _pricelistId = existing.pricelistId;
      _salespersonId = (existing.userId != null && existing.userId! > 0)
          ? existing.userId
          : fallbackSalespersonId;
      _salespersonName = existing.userName.trim().isNotEmpty
          ? existing.userName.trim()
          : fallbackSalespersonName;
      _notesController.text = existing.notes;
      _lines = List<SalesOrderLine>.from(existing.lines);
    } else {
      _orderDate = DateTime.now();
      _status = SalesOrderStatus.draft;
      _salespersonId = fallbackSalespersonId;
      _salespersonName = fallbackSalespersonName;
      _lines = <SalesOrderLine>[];
    }
    _loadReferenceData();
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _loadReferenceData() async {
    setState(() {
      _isLoadingFormData = true;
      _loadError = null;
    });

    try {
      final bool needsCurrentSalesperson =
          _salespersonId == null ||
          _salespersonId! <= 0 ||
          _salespersonName.trim().isEmpty;

      final List<dynamic> results = await Future.wait<dynamic>(
        <Future<dynamic>>[
          widget.repository.fetchCustomers(limit: 50),
          widget.repository.fetchProducts(limit: 100),
          widget.repository.fetchLookups(),
          if (needsCurrentSalesperson)
            widget.repository.fetchCurrentSalesperson().catchError(
              (Object _) => null,
            ),
        ],
      );

      if (!mounted) {
        return;
      }

      final List<Customer> fetchedCustomers = results[0] as List<Customer>;
      if (_selectedCustomer != null &&
          !fetchedCustomers.contains(_selectedCustomer)) {
        fetchedCustomers.insert(0, _selectedCustomer!);
      }

      final SalesLookupsBundle lookups = results[2] as SalesLookupsBundle;
      final SalespersonOption? currentSalesperson = results.length > 3
          ? results[3] as SalespersonOption?
          : null;

      int? resolvedSalespersonId = _salespersonId;
      if ((resolvedSalespersonId == null || resolvedSalespersonId <= 0) &&
          currentSalesperson != null &&
          currentSalesperson.id > 0) {
        resolvedSalespersonId = currentSalesperson.id;
      }

      String resolvedSalespersonName = _salespersonName.trim();
      if (resolvedSalespersonName.isEmpty &&
          currentSalesperson != null &&
          (resolvedSalespersonId == null ||
              resolvedSalespersonId == currentSalesperson.id) &&
          currentSalesperson.name.trim().isNotEmpty) {
        resolvedSalespersonName = currentSalesperson.name.trim();
      }
      if (resolvedSalespersonName.isEmpty && resolvedSalespersonId != null) {
        for (final SalespersonOption s in lookups.salespersons) {
          if (s.id == resolvedSalespersonId && s.name.trim().isNotEmpty) {
            resolvedSalespersonName = s.name.trim();
            break;
          }
        }
      }

      setState(() {
        _customers = fetchedCustomers;
        _products = results[1] as List<Product>;
        _lookups = lookups;
        _salespersonId = resolvedSalespersonId;
        _salespersonName = resolvedSalespersonName;
        _isLoadingFormData = false;
      });
    } on ApiException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _loadError = error.message;
        _isLoadingFormData = false;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _loadError = 'Unable to load customers, products, and lookups.';
        _isLoadingFormData = false;
      });
    }
  }

  double get _grossSubtotal => _lines.fold(
    0.0,
    (double sum, SalesOrderLine line) => sum + line.grossAmount,
  );

  double get _totalDiscount => _lines.fold(
    0.0,
    (double sum, SalesOrderLine line) => sum + line.discountAmount,
  );

  double get _grandTotal => _lines.fold(
    0.0,
    (double sum, SalesOrderLine line) => sum + line.subtotal,
  );

  Future<void> _openCreateCustomerDialog() async {
    final Customer? created = await showDialog<Customer>(
      context: context,
      builder: (BuildContext context) {
        return CreateCustomerDialog(
          onCreateCustomer:
              ({
                required String name,
                String email = '',
                String phone = '',
                String company = '',
              }) {
                return widget.repository.createCustomer(
                  name: name,
                  email: email,
                  phone: phone,
                  company: company,
                );
              },
        );
      },
    );

    if (created == null || !mounted) {
      return;
    }

    setState(() {
      if (!_customers.contains(created)) {
        _customers = <Customer>[created, ..._customers];
      }
      _selectedCustomer = created;
      _customerFieldKey.currentState?.didChange(created);
    });
  }

  Future<void> _pickOrderDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _orderDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: SalesOrderTheme.primaryTeal,
              onPrimary: SalesOrderTheme.cardWhite,
              surface: SalesOrderTheme.cardWhite,
              onSurface: SalesOrderTheme.textDark,
            ),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );

    if (picked != null && mounted) {
      setState(() {
        _orderDate = picked;
      });
    }
  }

  Future<void> _openProductLineSheet({int? editIndex}) async {
    if (_isLineSheetOpen || _isSaving) {
      return;
    }

    _isLineSheetOpen = true;
    try {
      final SalesOrderLine? existingLine = editIndex != null
          ? _lines[editIndex]
          : null;
      final SalesOrderLine? result = await ProductLineBottomSheet.show(
        context,
        products: _products,
        onSearchProducts: (String query) =>
            widget.repository.fetchProducts(search: query, limit: 100),
        uoms: _lookups.uoms,
        taxes: _lookups.taxes,
        currencySymbol: _currency,
        existingLine: existingLine,
      );

      if (result == null || !mounted) {
        return;
      }

      setState(() {
        _linesError = null;
        if (editIndex != null) {
          _lines[editIndex] = result;
        } else {
          _lines.add(result);
        }
      });
    } finally {
      _isLineSheetOpen = false;
    }
  }

  Future<void> _showAddOrderLineOptions() async {
    final String? choice = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: SalesOrderTheme.cardWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (BuildContext sheetContext) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFCBD5E1),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'Add Order Line',
                  style: TextStyle(
                    color: SalesOrderTheme.textDark,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: _AddLineOptionButton(
                        icon: Icons.camera_alt_outlined,
                        label: 'Camera',
                        onTap: () => Navigator.of(sheetContext).pop('camera'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _AddLineOptionButton(
                        icon: Icons.search_rounded,
                        label: 'Search Product',
                        onTap: () => Navigator.of(sheetContext).pop('search'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );

    if (!mounted) return;
    if (choice == 'camera') {
      await _scanBarcodeAndAddProduct();
    } else if (choice == 'search') {
      await _openProductLineSheet();
    }
  }

  Future<void> _scanBarcodeAndAddProduct() async {
    final String? scannedCode = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (_) => const BarcodeScannerScreen(),
      ),
    );

    if (!mounted || scannedCode == null || scannedCode.trim().isEmpty) {
      return;
    }

    final String code = scannedCode.trim();
    final String normalizedCode = code.toLowerCase();

    Product? matched;
    for (final Product p in _products) {
      if (p.barcode.trim().toLowerCase() == normalizedCode) {
        matched = p;
        break;
      }
    }

    if (matched == null) {
      try {
        final List<Product> remote = await widget.repository.fetchProducts(
          search: code,
          limit: 20,
        );
        for (final Product p in remote) {
          if (p.barcode.trim().toLowerCase() == normalizedCode) {
            matched = p;
            break;
          }
        }
        if (matched == null && remote.length == 1) {
          matched = remote.first;
        }
      } catch (_) {
        // Handled by not-found message below.
      }
    }

    if (!mounted) return;

    if (matched == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('No product found for barcode: $code'),
          backgroundColor: SalesOrderTheme.errorRed,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final Product found = matched;
    setState(() {
      _linesError = null;
      final int existingIndex = _lines.indexWhere(
        (SalesOrderLine line) => line.product.id == found.id,
      );
      if (existingIndex >= 0) {
        final SalesOrderLine existing = _lines[existingIndex];
        _lines[existingIndex] = SalesOrderLine(
          id: existing.id,
          product: existing.product,
          quantity: existing.quantity + 1,
          unitOfMeasureId: existing.unitOfMeasureId,
          unitOfMeasure: existing.unitOfMeasure,
          unitPrice: existing.unitPrice,
          discountPercent: existing.discountPercent,
          taxIds: existing.taxIds,
          taxes: existing.taxes,
        );
      } else {
        _lines.add(
          SalesOrderLine(
            product: found,
            quantity: 1,
            unitOfMeasureId: found.defaultUomId,
            unitOfMeasure: found.defaultUom,
            unitPrice: found.unitPrice,
            taxIds: found.taxes.map((TaxOption t) => t.id).toList(),
            taxes: found.taxes,
          ),
        );
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Added ${found.name}'),
        backgroundColor: SalesOrderTheme.primaryTeal,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _removeLine(int index) {
    setState(() {
      _lines.removeAt(index);
    });
  }

  Future<void> _saveOrder() async {
    if (_isSaving) {
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _saveError = null;
    });

    final bool formValid = _formKey.currentState?.validate() ?? false;
    if (_lines.isEmpty) {
      setState(() {
        _linesError = 'Please add at least one product line.';
      });
      return;
    }

    if (!formValid) {
      return;
    }

    final Customer? customer = _selectedCustomer;
    if (customer == null) {
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final List<SalesOrderLine> orderLines = List<SalesOrderLine>.unmodifiable(
        _lines,
      );

      final SalesOrder saved;
      if (_isEditing) {
        saved = await widget.repository.updateOrder(
          widget.existingOrder!.copyWith(
            customer: customer,
            orderDate: _orderDate,
            status: _status,
            lines: orderLines,
            paymentTermId: _paymentTermId,
            pricelistId: _pricelistId,
            userId: _salespersonId,
            notes: _notesController.text.trim(),
          ),
        );
      } else {
        saved = await widget.repository.createOrder(
          customer: customer,
          orderDate: _orderDate,
          lines: orderLines,
          paymentTermId: _paymentTermId,
          pricelistId: _pricelistId,
          userId: _salespersonId,
          notes: _notesController.text.trim(),
        );
      }

      if (!mounted) {
        return;
      }
      Navigator.of(context).pop(saved);
    } on ApiException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _saveError = error.message;
        _isSaving = false;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _saveError = 'Failed to save sales order. Your entries are preserved.';
        _isSaving = false;
      });
    }
  }

  String get _resolvedSalespersonLabel {
    if (_salespersonName.trim().isNotEmpty) {
      return _salespersonName.trim();
    }
    if (_salespersonId != null) {
      for (final SalespersonOption option in _lookups.salespersons) {
        if (option.id == _salespersonId && option.name.trim().isNotEmpty) {
          return option.name.trim();
        }
      }
      if (_salespersonId! > 0) {
        return 'User #$_salespersonId';
      }
    }
    return '';
  }

  @override
  Widget build(BuildContext context) {
    final String screenTitle = _isEditing
        ? 'Edit ${widget.existingOrder!.orderNumber}'
        : 'Create Sales Order';

    return Scaffold(
      backgroundColor: SalesOrderTheme.backgroundSoft,
      appBar: AppBar(
        backgroundColor: SalesOrderTheme.cardWhite,
        surfaceTintColor: SalesOrderTheme.cardWhite,
        foregroundColor: SalesOrderTheme.textDark,
        elevation: 0,
        title: Text(
          screenTitle,
          style: const TextStyle(
            color: SalesOrderTheme.textDark,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(
            height: 1,
            thickness: 1,
            color: SalesOrderTheme.borderSubtle,
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: _isLoadingFormData
                ? const Center(
                    child: CircularProgressIndicator(
                      color: SalesOrderTheme.primaryTeal,
                    ),
                  )
                : Form(
                    key: _formKey,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (_loadError != null) ...[
                            _ErrorBanner(
                              message: _loadError!,
                              actionLabel: 'Retry',
                              onAction: _loadReferenceData,
                            ),
                            const SizedBox(height: 14),
                          ],
                          if (_saveError != null) ...[
                            _ErrorBanner(message: _saveError!),
                            const SizedBox(height: 14),
                          ],
                          _buildCustomerAndOrderDetailsCard(),
                          const SizedBox(height: 18),
                          Row(
                            children: [
                              const Expanded(
                                child: Text(
                                  'Order Lines',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: SalesOrderTheme.textDark,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              TextButton.icon(
                                key: const Key('add_order_line_button'),
                                onPressed: _isSaving
                                    ? null
                                    : _showAddOrderLineOptions,
                                style: TextButton.styleFrom(
                                  foregroundColor: SalesOrderTheme.primaryTeal,
                                ),
                                icon: const Icon(
                                  Icons.add_circle_outline,
                                  size: 18,
                                ),
                                label: const Text(
                                  'Add Line',
                                  style: TextStyle(fontWeight: FontWeight.w600),
                                ),
                              ),
                            ],
                          ),
                          if (_linesError != null) ...[
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Text(
                                _linesError!,
                                style: const TextStyle(
                                  color: SalesOrderTheme.errorRed,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(height: 6),
                          if (_lines.isEmpty)
                            Container(
                              key: const Key('empty_order_lines_notice'),
                              padding: const EdgeInsets.all(18),
                              decoration: BoxDecoration(
                                color: SalesOrderTheme.cardWhite,
                                borderRadius: BorderRadius.circular(
                                  SalesOrderTheme.cardRadius,
                                ),
                                border: Border.all(
                                  color: SalesOrderTheme.borderSubtle,
                                ),
                              ),
                              child: const Text(
                                'No product lines added yet. Tap "Add Line" to add a product.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: SalesOrderTheme.textMuted,
                                  fontSize: 13.5,
                                ),
                              ),
                            )
                          else ...[
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE7EDF1),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Row(
                                children: [
                                  SizedBox(
                                    width: 28,
                                    child: Center(
                                      child: Text(
                                        '#',
                                        style: TextStyle(
                                          color: SalesOrderTheme.primaryTeal,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      'Product',
                                      style: TextStyle(
                                        color: SalesOrderTheme.textDark,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            for (int i = 0; i < _lines.length; i++)
                              OrderLineCompactRow(
                                index: i,
                                line: _lines[i],
                                currencySymbol: _currency,
                                onEdit: () =>
                                    _openProductLineSheet(editIndex: i),
                                onDelete: () => _removeLine(i),
                              ),
                            const SizedBox(height: 10),
                          ],
                          const SizedBox(height: 4),
                          _buildNotesCard(),
                        ],
                      ),
                    ),
                  ),
          ),
        ),
      ),
      bottomNavigationBar: _isLoadingFormData ? null : _buildStickyBottomBar(),
    );
  }

  Widget _buildCustomerAndOrderDetailsCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: SalesOrderTheme.cardWhite,
        borderRadius: BorderRadius.circular(SalesOrderTheme.cardRadius),
        border: Border.all(color: SalesOrderTheme.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Customer & Order Info',
                  style: TextStyle(
                    color: SalesOrderTheme.textDark,
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (_isEditing)
                OrderStatusBadge(
                  status: _status,
                  labelOverride: widget.existingOrder?.displayState,
                ),
            ],
          ),
          const SizedBox(height: 14),
          SearchableCustomerField(
            fieldKey: _customerFieldKey,
            initialCustomers: _customers,
            onSearchCustomers: (String query) =>
                widget.repository.fetchCustomers(search: query, limit: 50),
            selectedCustomer: _selectedCustomer,
            enabled: !_isEditing,
            onCustomerSelected: (Customer customer) {
              setState(() {
                _selectedCustomer = customer;
              });
            },
            onAddNewCustomerRequested: _openCreateCustomerDialog,
          ),
          // const SizedBox(height: 14),

          // InkWell(
          //   key: const Key('order_date_picker_button'),
          //   onTap: _pickOrderDate,
          //   borderRadius: BorderRadius.circular(12),
          //   child: InputDecorator(
          //     decoration: SalesOrderTheme.inputDecoration(
          //       labelText: 'Order Date',
          //       prefixIcon: Icons.calendar_today_outlined,
          //     ).copyWith(
          //       floatingLabelBehavior: FloatingLabelBehavior.always,
          //     ),
          //     child: Text(
          //       SalesOrderFormatters.formatDate(_orderDate),
          //       style: const TextStyle(
          //         color: SalesOrderTheme.textDark,
          //         fontSize: 14.5,
          //       ),
          //     ),
          //   ),
          // ),
          // if (_lookups.paymentTerms.isNotEmpty) ...[
          //   const SizedBox(height: 14),
          //   InputDecorator(
          //     decoration: SalesOrderTheme.inputDecoration(
          //       labelText: 'Payment Terms',
          //     ).copyWith(
          //       floatingLabelBehavior: FloatingLabelBehavior.always,
          //       contentPadding: const EdgeInsets.symmetric(
          //         horizontal: 12,
          //         vertical: 4,
          //       ),
          //     ),
          //     child: DropdownButtonHideUnderline(
          //       child: DropdownButton<int?>(
          //         key: const Key('payment_term_dropdown'),
          //         value: _lookups.paymentTerms
          //                 .any((PaymentTermOption p) => p.id == _paymentTermId)
          //             ? _paymentTermId
          //             : null,
          //         isExpanded: true,
          //         dropdownColor: SalesOrderTheme.cardWhite,
          //         hint: const Text('Default payment terms'),
          //         items: <DropdownMenuItem<int?>>[
          //           const DropdownMenuItem<int?>(
          //             value: null,
          //             child: Text('Default payment terms'),
          //           ),
          //           ..._lookups.paymentTerms.map(
          //             (PaymentTermOption p) => DropdownMenuItem<int?>(
          //               value: p.id,
          //               child: Text(
          //                 p.name,
          //                 overflow: TextOverflow.ellipsis,
          //               ),
          //             ),
          //           ),
          //         ],
          //         onChanged: (int? value) {
          //           setState(() => _paymentTermId = value);
          //         },
          //       ),
          //     ),
          //   ),
          // ],
          // if (_lookups.pricelists.isNotEmpty ||
          //     _resolvedSalespersonLabel.isNotEmpty) ...[
          //   const SizedBox(height: 14),
          //   Row(
          //     children: [
          //       if (_lookups.pricelists.isNotEmpty)
          //         Expanded(
          //           child: InputDecorator(
          //             decoration: SalesOrderTheme.inputDecoration(
          //               labelText: 'Pricelist',
          //             ).copyWith(
          //               floatingLabelBehavior: FloatingLabelBehavior.always,
          //               contentPadding: const EdgeInsets.symmetric(
          //                 horizontal: 12,
          //                 vertical: 4,
          //               ),
          //             ),
          //             child: DropdownButtonHideUnderline(
          //               child: DropdownButton<int?>(
          //                 key: const Key('pricelist_dropdown'),
          //                 value: _lookups.pricelists
          //                         .any((PricelistOption p) => p.id == _pricelistId)
          //                     ? _pricelistId
          //                     : null,
          //                 isExpanded: true,
          //                 dropdownColor: SalesOrderTheme.cardWhite,
          //                 hint: const Text('Default'),
          //                 items: <DropdownMenuItem<int?>>[
          //                   const DropdownMenuItem<int?>(
          //                     value: null,
          //                     child: Text('Default'),
          //                   ),
          //                   ..._lookups.pricelists.map(
          //                     (PricelistOption p) => DropdownMenuItem<int?>(
          //                       value: p.id,
          //                       child: Text(
          //                         p.name,
          //                         overflow: TextOverflow.ellipsis,
          //                       ),
          //                     ),
          //                   ),
          //                 ],
          //                 onChanged: (int? value) {
          //                   setState(() => _pricelistId = value);
          //                 },
          //               ),
          //             ),
          //           ),
          //         ),
          //       if (_lookups.pricelists.isNotEmpty &&
          //           _resolvedSalespersonLabel.isNotEmpty)
          //         const SizedBox(width: 12),
          //       if (_resolvedSalespersonLabel.isNotEmpty)
          //         Expanded(
          //           child: InputDecorator(
          //             key: const Key('salesperson_readonly_field'),
          //             decoration: SalesOrderTheme.inputDecoration(
          //               labelText: 'Salesperson',
          //               prefixIcon: Icons.person_outline,
          //             ).copyWith(
          //               floatingLabelBehavior: FloatingLabelBehavior.always,
          //             ),
          //             child: Text(
          //               _resolvedSalespersonLabel,
          //               maxLines: 1,
          //               overflow: TextOverflow.ellipsis,
          //               style: const TextStyle(
          //                 color: SalesOrderTheme.textDark,
          //                 fontSize: 14.5,
          //               ),
          //             ),
          //           ),
          //         ),
          //     ],
          //   ),
          // ],
        ],
      ),
    );
  }

  Widget _buildNotesCard() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: SalesOrderTheme.cardWhite,
        borderRadius: BorderRadius.circular(SalesOrderTheme.cardRadius),
        border: Border.all(color: SalesOrderTheme.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Internal note',
            style: TextStyle(
              color: SalesOrderTheme.textMuted,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          TextFormField(
            key: const Key('order_notes_field'),
            controller: _notesController,
            minLines: 1,
            maxLines: 3,
            style: const TextStyle(
              color: SalesOrderTheme.textDark,
              fontSize: 14,
            ),
            decoration: InputDecoration(
              hintText: 'Add delivery instructions or notes...',
              hintStyle: TextStyle(
                color: SalesOrderTheme.textMuted.withValues(alpha: 0.7),
                fontSize: 13.5,
              ),
              border: InputBorder.none,
              isDense: true,
              contentPadding: const EdgeInsets.only(top: 6),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStickyBottomBar() {
    final double totalUnits = _lines.fold<double>(
      0,
      (double sum, SalesOrderLine line) => sum + line.quantity,
    );
    final String unitsText = totalUnits == totalUnits.roundToDouble()
        ? '${totalUnits.toInt()} units'
        : '${totalUnits.toStringAsFixed(1)} units';

    return Container(
      decoration: const BoxDecoration(
        color: SalesOrderTheme.cardWhite,
        border: Border(
          top: BorderSide(color: SalesOrderTheme.borderSubtle),
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 8,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total · $unitsText',
                      style: const TextStyle(
                        color: SalesOrderTheme.textMuted,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      SalesOrderFormatters.formatCurrency(
                        _grandTotal,
                        symbol: _currency,
                      ),
                      key: const Key('order_total_value'),
                      style: const TextStyle(
                        color: SalesOrderTheme.primaryTeal,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                height: 46,
                child: FilledButton(
                  key: const Key('save_sales_order_button'),
                  onPressed: _isSaving ? null : _saveOrder,
                  style: FilledButton.styleFrom(
                    backgroundColor: SalesOrderTheme.primaryTeal,
                    foregroundColor: SalesOrderTheme.cardWhite,
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: SalesOrderTheme.cardWhite,
                          ),
                        )
                      : Text(
                          _isEditing ? 'Update order' : 'Save order',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddLineOptionButton extends StatelessWidget {
  const _AddLineOptionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFFBF7F1),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: SalesOrderTheme.primaryTeal,
              width: 1.2,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: SalesOrderTheme.primaryTeal,
                size: 22,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: SalesOrderTheme.textDark,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message, this.actionLabel, this.onAction});

  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: SalesOrderTheme.errorSurface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: SalesOrderTheme.errorRed.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.error_outline,
            color: SalesOrderTheme.errorRed,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: SalesOrderTheme.errorRed,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          if (actionLabel != null && onAction != null)
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                foregroundColor: SalesOrderTheme.errorRed,
                visualDensity: VisualDensity.compact,
              ),
              child: Text(actionLabel!),
            ),
        ],
      ),
    );
  }
}
