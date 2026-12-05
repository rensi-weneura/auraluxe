import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/network/api_exceptions.dart';
import 'data/sales_order_repository.dart';
import 'models/lookup_models.dart';
import 'models/sales_order_models.dart';
import 'sales_order_form_screen.dart';
import 'theme/sales_order_theme.dart';
import 'widgets/sales_order_card.dart';

/// Odoo-inspired Sales Orders list, search, and filter screen connected to `/api/sales/orders`.
class SalesOrdersScreen extends StatefulWidget {
  const SalesOrdersScreen({
    super.key,
    required this.repository,
    this.currencySymbol = '₹',
    this.currentUserId,
    this.currentUserName,
    this.isAdmin = true,
    this.onLogout,
  });

  final SalesOrderRepository repository;
  final String currencySymbol;
  final int? currentUserId;
  final String? currentUserName;
  final bool isAdmin;
  final VoidCallback? onLogout;

  @override
  State<SalesOrdersScreen> createState() => _SalesOrdersScreenState();
}

class _SalesOrdersScreenState extends State<SalesOrdersScreen> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _creatorController = TextEditingController();
  Timer? _searchDebounce;

  SalesOrderFilter _activeFilter = SalesOrderFilter.all;
  int? _selectedCreatorId;
  List<SalespersonOption> _creators = <SalespersonOption>[];
  List<SalesOrder> _orders = <SalesOrder>[];
  bool _isLoading = true;
  bool _isLoadingMore = false;
  bool _isActionBusy = false;
  String? _errorMessage;
  int _currentPage = 1;
  int _totalPages = 1;
  int _totalCount = 0;

  @override
  void initState() {
    super.initState();
    _activeFilter = widget.isAdmin
        ? SalesOrderFilter.all
        : SalesOrderFilter.draft;
    _loadOrders(page: 1);
  }

  void _mergeCreators(Iterable<SalespersonOption> incoming) {
    final Map<int, SalespersonOption> byId = <int, SalespersonOption>{
      for (final SalespersonOption c in _creators) c.id: c,
    };
    for (final SalespersonOption item in incoming) {
      if (item.id > 0 && item.name.trim().isNotEmpty) {
        byId[item.id] = SalespersonOption(id: item.id, name: item.name.trim());
      }
    }
    final List<SalespersonOption> merged = byId.values.toList()
      ..sort(
        (SalespersonOption a, SalespersonOption b) =>
            a.name.toLowerCase().compareTo(b.name.toLowerCase()),
      );
    setState(() {
      _creators = merged;
    });
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    _creatorController.dispose();
    super.dispose();
  }

  Future<void> _loadOrders({required int page, bool append = false}) async {
    if (append) {
      setState(() => _isLoadingMore = true);
    } else {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final SalesOrdersPage result = await widget.repository.fetchOrders(
        search: _searchController.text.trim(),
        filter: widget.isAdmin ? _activeFilter : SalesOrderFilter.draft,
        createdByUserId: _selectedCreatorId,
        page: page,
        limit: 20,
      );

      if (!mounted) {
        return;
      }

      _mergeCreators(
        result.orders
            .where(
              (SalesOrder o) =>
                  o.userId != null &&
                  o.userId! > 0 &&
                  o.userName.trim().isNotEmpty,
            )
            .map(
              (SalesOrder o) =>
                  SalespersonOption(id: o.userId!, name: o.userName.trim()),
            ),
      );

      setState(() {
        _orders = append
            ? <SalesOrder>[..._orders, ...result.orders]
            : result.orders;
        _currentPage = result.page;
        _totalPages = result.totalPages;
        _totalCount = result.totalCount;
        _isLoading = false;
        _isLoadingMore = false;
      });
    } on ApiException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _errorMessage = error.message;
        _isLoading = false;
        _isLoadingMore = false;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _errorMessage = 'Unable to load sales orders. Please try again.';
        _isLoading = false;
        _isLoadingMore = false;
      });
    }
  }

  void _onSearchChanged(String _) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 350), () {
      _loadOrders(page: 1);
    });
    setState(() {});
  }

  Future<void> _openCreateOrderForm() async {
    final SalesOrder? saved = await Navigator.of(context).push<SalesOrder>(
      MaterialPageRoute<SalesOrder>(
        builder: (BuildContext context) => SalesOrderFormScreen(
          repository: widget.repository,
          currencySymbol: widget.currencySymbol,
          defaultSalespersonId:
              widget.currentUserId ?? widget.repository.currentUserId,
          defaultSalespersonName:
              widget.currentUserName ?? widget.repository.currentUserName,
        ),
      ),
    );

    if (saved == null || !mounted) {
      return;
    }

    if (_activeFilter == SalesOrderFilter.confirmed) {
      setState(() {
        _activeFilter = SalesOrderFilter.all;
      });
    }
    await _loadOrders(page: 1);
    if (!mounted) {
      return;
    }
    _showFeedback('Created ${saved.orderNumber}');
  }

  Future<void> _openEditOrderForm(SalesOrder summaryOrder) async {
    if (_isActionBusy) {
      return;
    }
    setState(() => _isActionBusy = true);

    try {
      final SalesOrder detailed = await widget.repository.fetchOrderDetail(
        summaryOrder.id,
      );
      if (!mounted) {
        return;
      }
      setState(() => _isActionBusy = false);

      final SalesOrder? saved = await Navigator.of(context).push<SalesOrder>(
        MaterialPageRoute<SalesOrder>(
          builder: (BuildContext context) => SalesOrderFormScreen(
            repository: widget.repository,
            existingOrder: detailed,
            currencySymbol: detailed.currencySymbol,
            defaultSalespersonId:
                widget.currentUserId ?? widget.repository.currentUserId,
            defaultSalespersonName:
                widget.currentUserName ?? widget.repository.currentUserName,
          ),
        ),
      );

      if (saved == null || !mounted) {
        return;
      }

      await _loadOrders(page: 1);
      if (!mounted) {
        return;
      }
      _showFeedback('Updated ${saved.orderNumber}');
    } on ApiException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() => _isActionBusy = false);
      _showFeedback(error.message, isError: true);
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() => _isActionBusy = false);
      _showFeedback('Unable to load order details.', isError: true);
    }
  }

  Future<void> _handleCardAction(
    SalesOrder order,
    SalesOrderCardAction action,
  ) async {
    if (action == SalesOrderCardAction.edit) {
      await _openEditOrderForm(order);
      return;
    }

    if (action == SalesOrderCardAction.delete) {
      final bool? confirmed = await showDialog<bool>(
        context: context,
        builder: (BuildContext dialogContext) {
          return AlertDialog(
            backgroundColor: SalesOrderTheme.cardWhite,
            title: const Text('Delete Sales Order'),
            content: Text(
              'Delete ${order.orderNumber}? This action cannot be undone.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                style: FilledButton.styleFrom(
                  backgroundColor: SalesOrderTheme.errorRed,
                  foregroundColor: SalesOrderTheme.cardWhite,
                ),
                child: const Text('Delete'),
              ),
            ],
          );
        },
      );
      if (confirmed != true) {
        return;
      }
    }

    setState(() => _isActionBusy = true);
    try {
      String message;
      switch (action) {
        case SalesOrderCardAction.cancel:
          await widget.repository.cancelOrder(order.id);
          message = 'Cancelled ${order.orderNumber}';
        case SalesOrderCardAction.resetToDraft:
          await widget.repository.resetToDraft(order.id);
          message = 'Reset ${order.orderNumber} to draft';
        case SalesOrderCardAction.delete:
          await widget.repository.deleteOrder(order.id);
          message = 'Deleted ${order.orderNumber}';
        case SalesOrderCardAction.edit:
          message = '';
      }

      if (!mounted) {
        return;
      }
      setState(() => _isActionBusy = false);
      await _loadOrders(page: 1);
      if (mounted && message.isNotEmpty) {
        _showFeedback(message);
      }
    } on ApiException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() => _isActionBusy = false);
      _showFeedback(error.message, isError: true);
    }
  }

  void _showFeedback(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError
            ? SalesOrderTheme.errorRed
            : SalesOrderTheme.primaryTeal,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SalesOrderTheme.backgroundSoft,
      appBar: AppBar(
        backgroundColor: SalesOrderTheme.cardWhite,
        surfaceTintColor: SalesOrderTheme.cardWhite,
        foregroundColor: SalesOrderTheme.textDark,
        elevation: 0,
        title: const Text(
          'Sales Orders',
          style: TextStyle(
            color: SalesOrderTheme.textDark,
            fontSize: 20,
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
      floatingActionButton: FloatingActionButton(
        key: const Key('create_sales_order_fab'),
        onPressed: _openCreateOrderForm,
        backgroundColor: SalesOrderTheme.primaryTeal,
        foregroundColor: SalesOrderTheme.cardWhite,
        tooltip: 'Create Sales Order',
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: const Icon(Icons.add),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_isActionBusy)
                  const LinearProgressIndicator(
                    minHeight: 2,
                    color: SalesOrderTheme.primaryTeal,
                    backgroundColor: SalesOrderTheme.primaryTealTint,
                  ),
                _buildSearchAndFilters(),
                Expanded(child: _buildOrdersList()),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOrdersList() {
    if (_isLoading && _orders.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: SalesOrderTheme.primaryTeal),
      );
    }

    if (_errorMessage != null && _orders.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: SalesOrderTheme.cardWhite,
              borderRadius: BorderRadius.circular(SalesOrderTheme.cardRadius),
              border: Border.all(color: SalesOrderTheme.borderSubtle),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.cloud_off_outlined,
                  size: 40,
                  color: SalesOrderTheme.errorRed,
                ),
                const SizedBox(height: 12),
                Text(
                  _errorMessage!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: SalesOrderTheme.textMuted,
                    fontSize: 13.5,
                  ),
                ),
                const SizedBox(height: 14),
                FilledButton(
                  onPressed: () => _loadOrders(page: 1),
                  style: FilledButton.styleFrom(
                    backgroundColor: SalesOrderTheme.primaryTeal,
                    foregroundColor: SalesOrderTheme.cardWhite,
                  ),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (_orders.isEmpty) {
      return _buildEmptyState();
    }

    final bool hasMore = _currentPage < _totalPages;
    return RefreshIndicator(
      color: SalesOrderTheme.primaryTeal,
      onRefresh: () => _loadOrders(page: 1),
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 92),
        itemCount: _orders.length + (hasMore ? 1 : 0),
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (BuildContext context, int index) {
          if (index == _orders.length) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: _isLoadingMore
                    ? const CircularProgressIndicator(
                        color: SalesOrderTheme.primaryTeal,
                      )
                    : OutlinedButton(
                        onPressed: () =>
                            _loadOrders(page: _currentPage + 1, append: true),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: SalesOrderTheme.primaryTeal,
                        ),
                        child: Text(
                          'Load More (${_orders.length}/$_totalCount)',
                        ),
                      ),
              ),
            );
          }

          final SalesOrder order = _orders[index];
          return SalesOrderCard(
            order: order,
            onEdit: () => _openEditOrderForm(order),
            onAction: (SalesOrderCardAction action) =>
                _handleCardAction(order, action),
          );
        },
      ),
    );
  }

  Widget _buildSearchAndFilters() {
    return Container(
      color: SalesOrderTheme.backgroundSoft,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            decoration: BoxDecoration(
              color: SalesOrderTheme.cardWhite,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: SalesOrderTheme.borderSubtle),
            ),
            child: TextField(
              key: const Key('sales_orders_search_field'),
              controller: _searchController,
              onChanged: _onSearchChanged,
              style: const TextStyle(
                color: SalesOrderTheme.textDark,
                fontSize: 14.5,
              ),
              decoration: InputDecoration(
                hintText: 'Search by order # or customer...',
                hintStyle: TextStyle(
                  color: SalesOrderTheme.textMuted.withValues(alpha: 0.75),
                  fontSize: 14,
                ),
                prefixIcon: const Icon(
                  Icons.search,
                  color: SalesOrderTheme.textMuted,
                  size: 20,
                ),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        key: const Key('sales_orders_clear_search_button'),
                        onPressed: () {
                          _searchController.clear();
                          _loadOrders(page: 1);
                        },
                        tooltip: 'Clear search',
                        icon: const Icon(
                          Icons.close,
                          color: SalesOrderTheme.textMuted,
                          size: 18,
                        ),
                      )
                    : null,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 14,
                ),
              ),
            ),
          ),
          if (widget.isAdmin) ...[
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: SalesOrderFilter.values.map((
                  SalesOrderFilter filter,
                ) {
                  final bool selected = _activeFilter == filter;
                  final String label = selected && !_isLoading
                      ? '${filter.label} ($_totalCount)'
                      : filter.label;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      key: Key('filter_chip_${filter.name}'),
                      label: Text(label),
                      selected: selected,
                      showCheckmark: false,
                      onSelected: (_) {
                        if (_activeFilter == filter) {
                          return;
                        }
                        setState(() {
                          _activeFilter = filter;
                        });
                        _loadOrders(page: 1);
                      },
                      backgroundColor: SalesOrderTheme.cardWhite,
                      selectedColor: SalesOrderTheme.primaryTeal,
                      side: BorderSide(
                        color: selected
                            ? SalesOrderTheme.primaryTeal
                            : SalesOrderTheme.borderSubtle,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          SalesOrderTheme.pillRadius,
                        ),
                      ),
                      labelStyle: TextStyle(
                        color: selected
                            ? SalesOrderTheme.cardWhite
                            : SalesOrderTheme.textDark,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
          if (_creators.isNotEmpty) ...[
            const SizedBox(height: 10),
            DropdownMenu<int?>(
              key: const Key('created_by_filter_dropdown'),
              controller: _creatorController,
              initialSelection: _selectedCreatorId,
              expandedInsets: EdgeInsets.zero,
              menuHeight: 280,
              enableFilter: true,
              enableSearch: true,
              requestFocusOnTap: true,
              hintText: 'Filter by Created By...',
              leadingIcon: Icon(
                Icons.person_outline,
                size: 18,
                color: _selectedCreatorId != null
                    ? SalesOrderTheme.primaryTeal
                    : SalesOrderTheme.textMuted,
              ),
              trailingIcon: _selectedCreatorId != null
                  ? IconButton(
                      key: const Key('clear_created_by_filter_button'),
                      onPressed: () {
                        _creatorController.clear();
                        FocusScope.of(context).unfocus();
                        setState(() {
                          _selectedCreatorId = null;
                        });
                        _loadOrders(page: 1);
                      },
                      tooltip: 'Clear creator filter',
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(
                        Icons.close,
                        size: 16,
                        color: SalesOrderTheme.primaryTeal,
                      ),
                    )
                  : const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: SalesOrderTheme.textMuted,
                    ),
              textStyle: const TextStyle(
                color: SalesOrderTheme.textDark,
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
              ),
              inputDecorationTheme: InputDecorationTheme(
                filled: true,
                fillColor: _selectedCreatorId != null
                    ? SalesOrderTheme.primaryTealTint
                    : SalesOrderTheme.cardWhite,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                hintStyle: TextStyle(
                  color: SalesOrderTheme.textMuted.withValues(alpha: 0.75),
                  fontSize: 13.5,
                  fontWeight: FontWeight.w400,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(
                    SalesOrderTheme.fieldRadius,
                  ),
                  borderSide: BorderSide(
                    color: _selectedCreatorId != null
                        ? SalesOrderTheme.primaryTeal
                        : SalesOrderTheme.borderSubtle,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(
                    SalesOrderTheme.fieldRadius,
                  ),
                  borderSide: const BorderSide(
                    color: SalesOrderTheme.primaryTeal,
                    width: 1.4,
                  ),
                ),
              ),
              menuStyle: MenuStyle(
                backgroundColor: const WidgetStatePropertyAll<Color>(
                  SalesOrderTheme.cardWhite,
                ),
                shape: WidgetStatePropertyAll<RoundedRectangleBorder>(
                  RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      SalesOrderTheme.fieldRadius,
                    ),
                    side: const BorderSide(color: SalesOrderTheme.borderSubtle),
                  ),
                ),
              ),
              dropdownMenuEntries: <DropdownMenuEntry<int?>>[
                ..._creators.map((SalespersonOption creator) {
                  return DropdownMenuEntry<int?>(
                    value: creator.id,
                    label: creator.name,
                  );
                }),
                const DropdownMenuEntry<int?>(
                  value: -1,
                  label: 'No user found',
                  enabled: false,
                ),
              ],
              onSelected: (int? value) {
                if (value == -1) return;
                FocusScope.of(context).unfocus();
                if (value == null) {
                  _creatorController.clear();
                }
                if (_selectedCreatorId == value) return;
                setState(() {
                  _selectedCreatorId = value;
                });
                _loadOrders(page: 1);
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    final bool hasFilters =
        _searchController.text.trim().isNotEmpty ||
        _selectedCreatorId != null ||
        (widget.isAdmin && _activeFilter != SalesOrderFilter.all);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: SalesOrderTheme.cardWhite,
            borderRadius: BorderRadius.circular(SalesOrderTheme.cardRadius),
            border: Border.all(color: SalesOrderTheme.borderSubtle),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.receipt_long_outlined,
                size: 40,
                color: SalesOrderTheme.textMuted,
              ),
              const SizedBox(height: 12),
              const Text(
                'No matching sales orders',
                style: TextStyle(
                  color: SalesOrderTheme.textDark,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                hasFilters
                    ? 'Try adjusting your search term or status filter.'
                    : 'Tap the + button to create your first sales order.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: SalesOrderTheme.textMuted,
                  fontSize: 13.5,
                ),
              ),
              if (hasFilters) ...[
                const SizedBox(height: 14),
                TextButton(
                  onPressed: () {
                    _searchController.clear();
                    _creatorController.clear();
                    setState(() {
                      _selectedCreatorId = null;
                      _activeFilter = widget.isAdmin
                          ? SalesOrderFilter.all
                          : SalesOrderFilter.draft;
                    });
                    _loadOrders(page: 1);
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: SalesOrderTheme.primaryTeal,
                  ),
                  child: const Text('Clear Filters'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
