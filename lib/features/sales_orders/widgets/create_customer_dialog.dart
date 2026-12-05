import 'package:material_ui/material_ui.dart';

import '../../../core/network/api_exceptions.dart';
import '../models/sales_order_models.dart';
import '../theme/sales_order_theme.dart';

/// Modal dialog for creating a new Odoo customer via `POST /api/sales/customers`.
class CreateCustomerDialog extends StatefulWidget {
  const CreateCustomerDialog({
    super.key,
    required this.onCreateCustomer,
  });

  final Future<Customer> Function({
    required String name,
    String email,
    String phone,
    String company,
  }) onCreateCustomer;

  @override
  State<CreateCustomerDialog> createState() => _CreateCustomerDialogState();
}

class _CreateCustomerDialogState extends State<CreateCustomerDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _companyController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  bool _isSaving = false;
  String? _errorMessage;

  @override
  void dispose() {
    _nameController.dispose();
    _companyController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSaving) {
      return;
    }
    setState(() => _errorMessage = null);

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() => _isSaving = true);
    try {
      final Customer created = await widget.onCreateCustomer(
        name: _nameController.text.trim(),
        company: _companyController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
      );
      if (!mounted) {
        return;
      }
      Navigator.of(context).pop(created);
    } on ApiException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _errorMessage = error.message;
        _isSaving = false;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _errorMessage = 'Failed to create customer. Please try again.';
        _isSaving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: SalesOrderTheme.cardWhite,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: SalesOrderTheme.primaryTealTint,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.person_add_alt_1_outlined,
                        color: SalesOrderTheme.primaryTeal,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'Create New Customer',
                        style: TextStyle(
                          color: SalesOrderTheme.textDark,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed:
                          _isSaving ? null : () => Navigator.of(context).pop(),
                      tooltip: 'Close',
                      icon: const Icon(
                        Icons.close,
                        color: SalesOrderTheme.textMuted,
                        size: 20,
                      ),
                    ),
                  ],
                ),
                if (_errorMessage != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: SalesOrderTheme.errorSurface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: SalesOrderTheme.errorRed.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Text(
                      _errorMessage!,
                      style: const TextStyle(
                        color: SalesOrderTheme.errorRed,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                TextFormField(
                  key: const Key('new_customer_name_field'),
                  controller: _nameController,
                  enabled: !_isSaving,
                  textInputAction: TextInputAction.next,
                  textCapitalization: TextCapitalization.words,
                  style: const TextStyle(
                    color: SalesOrderTheme.textDark,
                    fontSize: 14.5,
                  ),
                  decoration: SalesOrderTheme.inputDecoration(
                    labelText: 'Customer Name *',
                    hintText: 'e.g. Acme Corp',
                    prefixIcon: Icons.person_outline,
                  ),
                  validator: (String? value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Customer name is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const Key('new_customer_company_field'),
                  controller: _companyController,
                  enabled: !_isSaving,
                  textInputAction: TextInputAction.next,
                  textCapitalization: TextCapitalization.words,
                  style: const TextStyle(
                    color: SalesOrderTheme.textDark,
                    fontSize: 14.5,
                  ),
                  decoration: SalesOrderTheme.inputDecoration(
                    labelText: 'Company',
                    hintText: 'Optional company note',
                    prefixIcon: Icons.business_outlined,
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const Key('new_customer_email_field'),
                  controller: _emailController,
                  enabled: !_isSaving,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  style: const TextStyle(
                    color: SalesOrderTheme.textDark,
                    fontSize: 14.5,
                  ),
                  decoration: SalesOrderTheme.inputDecoration(
                    labelText: 'Email',
                    hintText: 'orders@company.com',
                    prefixIcon: Icons.email_outlined,
                  ),
                  validator: (String? value) {
                    final String trimmed = value?.trim() ?? '';
                    if (trimmed.isEmpty) {
                      return null;
                    }
                    if (!trimmed.contains('@') || !trimmed.contains('.')) {
                      return 'Enter a valid email address';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const Key('new_customer_phone_field'),
                  controller: _phoneController,
                  enabled: !_isSaving,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _submit(),
                  style: const TextStyle(
                    color: SalesOrderTheme.textDark,
                    fontSize: 14.5,
                  ),
                  decoration: SalesOrderTheme.inputDecoration(
                    labelText: 'Phone',
                    hintText: '+1 555 0100',
                    prefixIcon: Icons.phone_outlined,
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed:
                          _isSaving ? null : () => Navigator.of(context).pop(),
                      style: TextButton.styleFrom(
                        foregroundColor: SalesOrderTheme.textMuted,
                      ),
                      child: const Text('Cancel'),
                    ),
                    const SizedBox(width: 10),
                    FilledButton(
                      key: const Key('save_new_customer_button'),
                      onPressed: _isSaving ? null : _submit,
                      style: FilledButton.styleFrom(
                        backgroundColor: SalesOrderTheme.primaryTeal,
                        foregroundColor: SalesOrderTheme.cardWhite,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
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
                          : const Text('Add Customer'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
