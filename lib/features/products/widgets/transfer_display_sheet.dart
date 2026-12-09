import 'package:material_ui/material_ui.dart';

import '../../../core/network/api_exceptions.dart';
import '../data/products_repository.dart';
import '../models/product_models.dart';

/// Bottom sheet matching Odoo's "Transfer Stock to Display" wizard.
class TransferDisplaySheet extends StatefulWidget {
  const TransferDisplaySheet({
    super.key,
    required this.productId,
    required this.initialWizard,
    required this.repository,
  });

  final int productId;
  final DisplayWizardData initialWizard;
  final ProductsRepository repository;

  @override
  State<TransferDisplaySheet> createState() => _TransferDisplaySheetState();
}

class _TransferDisplaySheetState extends State<TransferDisplaySheet> {
  static const Color _darkText = Color(0xFF202B36);
  static const Color _bodyText = Color(0xFF45535E);
  static const Color _mutedText = Color(0xFF66737D);
  static const Color _accent = Color(0xFFC68A48);
  static const Color _border = Color(0xFFE2E8F0);

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _qtyController;

  late DisplayWizardData _wizard;
  int? _selectedVariantId;
  int? _selectedPickingTypeId;
  int? _selectedLocationId;
  int? _selectedDestLocationId;

  bool _isRefreshing = false;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _wizard = widget.initialWizard;
    _selectedVariantId = _wizard.productId > 0 ? _wizard.productId : null;
    _selectedPickingTypeId = _wizard.pickingTypeId;
    _selectedLocationId = _wizard.locationId;
    _selectedDestLocationId = _resolveDefaultDestLocationId(_wizard);
    _qtyController = TextEditingController(
      text: _formatQty(_wizard.quantity > 0 ? _wizard.quantity : 1.0),
    );
  }

  static int? _resolveDefaultDestLocationId(DisplayWizardData wizard) {
    if (wizard.locationDestName.toLowerCase().contains('display') &&
        wizard.locationDestId != null) {
      return wizard.locationDestId;
    }
    for (final loc in wizard.locations) {
      if (loc.completeName.toLowerCase().contains('display')) {
        return loc.id;
      }
    }
    return wizard.locationDestId;
  }

  @override
  void dispose() {
    _qtyController.dispose();
    super.dispose();
  }

  Future<void> _reloadWizard() async {
    setState(() {
      _isRefreshing = true;
      _errorMessage = null;
    });

    try {
      final updated = await widget.repository.fetchDisplayWizard(
        widget.productId,
        variantId: _selectedVariantId,
        locationId: _selectedLocationId,
        locationDestId: _selectedDestLocationId,
        pickingTypeId: _selectedPickingTypeId,
      );
      if (!mounted) return;
      setState(() {
        _wizard = updated;
        _selectedVariantId =
            updated.productId > 0 ? updated.productId : _selectedVariantId;
        _selectedPickingTypeId = updated.pickingTypeId;
        _selectedLocationId = updated.locationId;
        _selectedDestLocationId = updated.locationDestId;
        _isRefreshing = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _isRefreshing = false;
        _errorMessage = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isRefreshing = false;
        _errorMessage = 'Failed to refresh display transfer details.';
      });
    }
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (!_wizard.canTransfer) return;

    final double qty =
        double.tryParse(_qtyController.text.trim()) ?? _wizard.quantity;

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      final result = await widget.repository.transferStockToDisplay(
        productId: widget.productId,
        variantId: _selectedVariantId,
        pickingTypeId: _selectedPickingTypeId,
        locationId: _selectedLocationId,
        locationDestId: _selectedDestLocationId,
        quantity: qty,
      );
      if (!mounted) return;
      Navigator.of(context).pop(result);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _errorMessage = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _errorMessage = 'Unable to transfer stock to display. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final unit = _wizard.uomName.isNotEmpty ? _wizard.uomName : 'Units';

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Center(
                    child: Container(
                      width: 38,
                      height: 4,
                      decoration: BoxDecoration(
                        color: _border,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Transfer Stock to Display',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: _darkText,
                          ),
                        ),
                      ),
                      if (_isRefreshing)
                        const Padding(
                          padding: EdgeInsets.only(right: 8),
                          child: SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: _accent,
                            ),
                          ),
                        ),
                      IconButton(
                        onPressed:
                            _isSubmitting ? null : () => Navigator.pop(context),
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(Icons.close_rounded, color: _mutedText),
                      ),
                    ],
                  ),
                  const Divider(height: 16, color: _border),

                  // Section 1: PRODUCT & QUANTITY
                  const _WizardSectionHeader(title: 'PRODUCT & QUANTITY'),
                  const SizedBox(height: 10),
                  if (_wizard.variants.length > 1)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: DropdownButtonFormField<int>(
                        initialValue: _wizard.variants.any(
                                (v) => v.id == _selectedVariantId)
                            ? _selectedVariantId
                            : null,
                        decoration: _inputDecoration('Product'),
                        isExpanded: true,
                        items: _wizard.variants
                            .map(
                              (v) => DropdownMenuItem<int>(
                                value: v.id,
                                child: Text(
                                  v.name,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (_isSubmitting || _isRefreshing)
                            ? null
                            : (int? value) {
                                if (value == null) return;
                                setState(() => _selectedVariantId = value);
                                _reloadWizard();
                              },
                      ),
                    )
                  else
                    _WizardReadOnlyRow(
                      label: 'Product',
                      value: _wizard.productName,
                    ),

                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: TextFormField(
                          key: const Key('display_qty_field'),
                          controller: _qtyController,
                          enabled: !_isSubmitting && _wizard.canTransfer,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: _inputDecoration('Display Quantity')
                              .copyWith(suffixText: unit),
                          validator: (String? value) {
                            final parsed =
                                double.tryParse((value ?? '').trim());
                            if (parsed == null || parsed <= 0) {
                              return 'Enter a valid quantity (> 0)';
                            }
                            if (_wizard.isStorable &&
                                parsed > _wizard.availableQty) {
                              return 'Exceeds available (${_formatQty(_wizard.availableQty)} $unit)';
                            }
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),
                  if (_wizard.pickingTypes.length > 1)
                    DropdownButtonFormField<int>(
                      initialValue: _wizard.pickingTypes
                              .any((pt) => pt.id == _selectedPickingTypeId)
                          ? _selectedPickingTypeId
                          : null,
                      decoration: _inputDecoration('Operation Type'),
                      isExpanded: true,
                      items: _wizard.pickingTypes
                          .map(
                            (pt) => DropdownMenuItem<int>(
                              value: pt.id,
                              child: Text(
                                pt.name,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (_isSubmitting || _isRefreshing)
                          ? null
                          : (int? value) {
                              setState(() => _selectedPickingTypeId = value);
                            },
                    )
                  else
                    _WizardReadOnlyRow(
                      label: 'Operation Type',
                      value: _wizard.pickingTypeName.isNotEmpty
                          ? _wizard.pickingTypeName
                          : 'Internal Transfer',
                    ),

                  const SizedBox(height: 18),

                  // Section 2: LOCATIONS
                  const _WizardSectionHeader(title: 'LOCATIONS'),
                  const SizedBox(height: 10),
                  if (_wizard.locations.length > 1)
                    DropdownButtonFormField<int>(
                      initialValue: _wizard.locations
                              .any((loc) => loc.id == _selectedLocationId)
                          ? _selectedLocationId
                          : null,
                      decoration: _inputDecoration('Source Location'),
                      isExpanded: true,
                      items: _wizard.locations
                          .map(
                            (loc) => DropdownMenuItem<int>(
                              value: loc.id,
                              child: Text(
                                loc.completeName,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (_isSubmitting || _isRefreshing)
                          ? null
                          : (int? value) {
                              if (value == null) return;
                              setState(() => _selectedLocationId = value);
                              _reloadWizard();
                            },
                    )
                  else
                    _WizardReadOnlyRow(
                      label: 'Source Location',
                      value: _wizard.locationName.isNotEmpty
                          ? _wizard.locationName
                          : 'WH/Stock',
                    ),
                  const SizedBox(height: 8),
                  _WizardReadOnlyRow(
                    label: 'Available in Source',
                    value: '${_formatQty(_wizard.availableQty)} $unit',
                  ),
                  const SizedBox(height: 12),
                  if (_wizard.locations.length > 1)
                    DropdownButtonFormField<int>(
                      key: ValueKey<int?>(_selectedDestLocationId),
                      initialValue: _wizard.locations
                              .any((loc) => loc.id == _selectedDestLocationId)
                          ? _selectedDestLocationId
                          : null,
                      decoration: _inputDecoration('Destination Location'),
                      isExpanded: true,
                      items: _wizard.locations
                          .map(
                            (loc) => DropdownMenuItem<int>(
                              value: loc.id,
                              child: Text(
                                loc.completeName,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (_isSubmitting || _isRefreshing)
                          ? null
                          : (int? value) {
                              if (value == null) return;
                              setState(() => _selectedDestLocationId = value);
                              _reloadWizard();
                            },
                    )
                  else
                    _WizardReadOnlyRow(
                      label: 'Destination Location',
                      value: _wizard.locationDestName.isNotEmpty
                          ? _wizard.locationDestName
                          : 'WH/Display',
                    ),
                  const SizedBox(height: 8),
                  _WizardReadOnlyRow(
                    label: 'Currently in Destination',
                    value: '${_formatQty(_wizard.displayCurrentQty)} $unit',
                  ),

                  if (_wizard.warning.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF3C7),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFF59E0B)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.warning_amber_rounded,
                            size: 18,
                            color: Color(0xFFB45309),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _wizard.warning,
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: Color(0xFF92400E),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  if (_errorMessage != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEE2E2),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFFCA5A5)),
                      ),
                      child: Text(
                        _errorMessage!,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: Color(0xFF991B1B),
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFBFDBFE)),
                    ),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          size: 18,
                          color: Color(0xFF1D4ED8),
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Saving will automatically create and validate an Internal Transfer from Source Location to Destination Location and set Display to Active.',
                            style: TextStyle(
                              fontSize: 12.5,
                              height: 1.4,
                              color: Color(0xFF1E3A8A),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _isSubmitting
                              ? null
                              : () => Navigator.of(context).pop(),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: _bodyText,
                            side: const BorderSide(color: _border),
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text('Cancel'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: ElevatedButton(
                          key: const Key('save_transfer_display_button'),
                          onPressed: (_isSubmitting ||
                                  _isRefreshing ||
                                  !_wizard.canTransfer)
                              ? null
                              : _submit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _accent,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor:
                                _accent.withValues(alpha: 0.45),
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: _isSubmitting
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text(
                                  'Save & Transfer',
                                  style: TextStyle(fontWeight: FontWeight.w600),
                                ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: _mutedText, fontSize: 13),
      filled: true,
      fillColor: const Color(0xFFFAF8F5),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: _border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: _border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: _accent, width: 1.5),
      ),
    );
  }

  static String _formatQty(double qty) {
    return qty == qty.roundToDouble()
        ? qty.toInt().toString()
        : qty.toStringAsFixed(2);
  }
}

class _WizardSectionHeader extends StatelessWidget {
  const _WizardSectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 11.5,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.6,
        color: _TransferDisplaySheetState._mutedText,
      ),
    );
  }
}

class _WizardReadOnlyRow extends StatelessWidget {
  const _WizardReadOnlyRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: _TransferDisplaySheetState._mutedText,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: _TransferDisplaySheetState._darkText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
