import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../core/network/api_exceptions.dart';
import '../models/sales_order_models.dart';
import '../theme/sales_order_theme.dart';

/// Compact searchable customer selector powered by `GET /api/sales/customers`.
class SearchableCustomerField extends StatelessWidget {
  const SearchableCustomerField({
    super.key,
    required this.fieldKey,
    required this.initialCustomers,
    required this.onSearchCustomers,
    required this.selectedCustomer,
    required this.onCustomerSelected,
    required this.onAddNewCustomerRequested,
    this.enabled = true,
  });

  final GlobalKey<FormFieldState<Customer>> fieldKey;
  final List<Customer> initialCustomers;
  final Future<List<Customer>> Function(String query) onSearchCustomers;
  final Customer? selectedCustomer;
  final ValueChanged<Customer> onCustomerSelected;
  final VoidCallback onAddNewCustomerRequested;
  final bool enabled;

  Future<void> _openPicker(BuildContext context) async {
    final _CustomerPickerResult? result =
        await showDialog<_CustomerPickerResult>(
      context: context,
      builder: (BuildContext dialogContext) {
        return _CustomerPickerDialog(
          initialCustomers: initialCustomers,
          onSearchCustomers: onSearchCustomers,
          selectedCustomer: selectedCustomer,
        );
      },
    );

    if (result == null) {
      return;
    }

    if (result.addNewRequested) {
      onAddNewCustomerRequested();
    } else if (result.selectedCustomer != null) {
      onCustomerSelected(result.selectedCustomer!);
      fieldKey.currentState?.didChange(result.selectedCustomer);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FormField<Customer>(
      key: fieldKey,
      initialValue: selectedCustomer,
      validator: (_) {
        if (selectedCustomer == null) {
          return 'Please select or create a customer';
        }
        return null;
      },
      builder: (FormFieldState<Customer> field) {
        return InkWell(
          key: const Key('customer_dropdown'),
          onTap: enabled ? () => _openPicker(context) : null,
          borderRadius: BorderRadius.circular(SalesOrderTheme.fieldRadius),
          child: InputDecorator(
            isEmpty: false,
            decoration: SalesOrderTheme.inputDecoration(
              labelText: 'Select Customer *',
              prefixIcon: Icons.business_outlined,
              suffixIcon: enabled
                  ? const Icon(
                      Icons.arrow_drop_down_rounded,
                      color: SalesOrderTheme.textMuted,
                    )
                  : null,
            ).copyWith(
              enabled: enabled,
              floatingLabelBehavior: FloatingLabelBehavior.always,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 14,
              ),
              errorText: field.errorText,
            ),
            child: Text(
              selectedCustomer?.name ?? 'Choose a customer',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: selectedCustomer != null && enabled
                    ? SalesOrderTheme.textDark
                    : SalesOrderTheme.textMuted,
                fontSize: 14.5,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CustomerPickerResult {
  const _CustomerPickerResult.selected(this.selectedCustomer)
      : addNewRequested = false;

  const _CustomerPickerResult.addNew()
      : selectedCustomer = null,
        addNewRequested = true;

  final Customer? selectedCustomer;
  final bool addNewRequested;
}

class _CustomerPickerDialog extends StatefulWidget {
  const _CustomerPickerDialog({
    required this.initialCustomers,
    required this.onSearchCustomers,
    required this.selectedCustomer,
  });

  final List<Customer> initialCustomers;
  final Future<List<Customer>> Function(String query) onSearchCustomers;
  final Customer? selectedCustomer;

  @override
  State<_CustomerPickerDialog> createState() => _CustomerPickerDialogState();
}

class _CustomerPickerDialogState extends State<_CustomerPickerDialog> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;
  List<Customer> _customers = <Customer>[];
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _customers = widget.initialCustomers;
    if (_customers.isEmpty) {
      _performSearch('');
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _performSearch(String query) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final List<Customer> results = await widget.onSearchCustomers(query);
      if (!mounted) {
        return;
      }
      setState(() {
        _customers = results;
        _isLoading = false;
      });
    } on ApiException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _errorMessage = error.message;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _errorMessage = 'Failed to search customers.';
        _isLoading = false;
      });
    }
  }

  static final RegExp _phoneQueryPattern = RegExp(r'^[+\d\s\-()]+$');
  static final RegExp _nonDigitPattern = RegExp(r'\D');

  bool _isShortPhoneQuery(String query) {
    final String trimmed = query.trim();
    if (trimmed.isEmpty || !_phoneQueryPattern.hasMatch(trimmed)) {
      return false;
    }
    final int digitCount = trimmed.replaceAll(_nonDigitPattern, '').length;
    return digitCount > 0 && digitCount < 5;
  }

  void _onQueryChanged(String value) {
    final String trimmed = value.trim();
    _debounce?.cancel();
    if (_isShortPhoneQuery(trimmed)) {
      setState(() {});
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 300), () {
      _performSearch(trimmed);
    });
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: SalesOrderTheme.cardWhite,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: SalesOrderTheme.borderSubtle),
      ),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440, maxHeight: 460),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 10, 10),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Select Customer',
                      style: TextStyle(
                        color: SalesOrderTheme.textDark,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    tooltip: 'Close',
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(
                      Icons.close,
                      color: SalesOrderTheme.textMuted,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
              child: TextField(
                key: const Key('customer_search_field'),
                controller: _searchController,
                onChanged: _onQueryChanged,
                style: const TextStyle(
                  color: SalesOrderTheme.textDark,
                  fontSize: 14,
                ),
                decoration: SalesOrderTheme.inputDecoration(
                  labelText: 'Search customers',
                  hintText: 'Type customer name or mobile...',
                  prefixIcon: Icons.search,
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          onPressed: () {
                            _searchController.clear();
                            _performSearch('');
                          },
                          tooltip: 'Clear search',
                          icon: const Icon(
                            Icons.close,
                            color: SalesOrderTheme.textMuted,
                            size: 18,
                          ),
                        )
                      : null,
                ),
              ),
            ),
            const Divider(
              height: 1,
              thickness: 1,
              color: SalesOrderTheme.borderSubtle,
            ),
            Flexible(
              child: _buildCustomerList(),
            ),
            const Divider(
              height: 1,
              thickness: 1,
              color: SalesOrderTheme.borderSubtle,
            ),
            InkWell(
              key: const Key('add_new_customer_menu_item'),
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(14),
              ),
              onTap: () => Navigator.of(context)
                  .pop(const _CustomerPickerResult.addNew()),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                decoration: const BoxDecoration(
                  color: SalesOrderTheme.primaryTealTint,
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(14),
                  ),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.person_add_alt_1_outlined,
                      color: SalesOrderTheme.primaryTeal,
                      size: 19,
                    ),
                    SizedBox(width: 8),
                    Text(
                      '+ Add New Customer',
                      style: TextStyle(
                        color: SalesOrderTheme.primaryTeal,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomerList() {
    if (_isShortPhoneQuery(_searchController.text)) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Text(
          'Enter at least 5 digits to search by mobile number.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: SalesOrderTheme.textMuted,
            fontSize: 13.5,
          ),
        ),
      );
    }

    if (_isLoading) {
      return const Padding(
        padding: EdgeInsets.all(28),
        child: Center(
          child: CircularProgressIndicator(color: SalesOrderTheme.primaryTeal),
        ),
      );
    }

    if (_errorMessage != null) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: SalesOrderTheme.errorRed,
                fontSize: 13.5,
              ),
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () => _performSearch(_searchController.text.trim()),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (_customers.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Text(
          'No customers match your search.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: SalesOrderTheme.textMuted,
            fontSize: 13.5,
          ),
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      padding: const EdgeInsets.symmetric(vertical: 4),
      itemCount: _customers.length,
      separatorBuilder: (_, _) => const Divider(
        height: 1,
        thickness: 1,
        color: SalesOrderTheme.backgroundSoft,
      ),
      itemBuilder: (BuildContext context, int index) {
        final Customer customer = _customers[index];
        final bool isSelected = customer == widget.selectedCustomer;
        return ListTile(
          key: Key('customer_option_${customer.id}'),
          dense: true,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 2,
          ),
          title: Text(
            customer.name,
            style: TextStyle(
              color: isSelected
                  ? SalesOrderTheme.primaryTeal
                  : SalesOrderTheme.textDark,
              fontSize: 14.5,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
          subtitle: customer.subtitle.isNotEmpty
              ? Text(
                  customer.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: SalesOrderTheme.textMuted,
                    fontSize: 12,
                  ),
                )
              : null,
          trailing: isSelected
              ? const Icon(
                  Icons.check_circle,
                  color: SalesOrderTheme.primaryTeal,
                  size: 19,
                )
              : null,
          onTap: () => Navigator.of(context)
              .pop(_CustomerPickerResult.selected(customer)),
        );
      },
    );
  }
}
