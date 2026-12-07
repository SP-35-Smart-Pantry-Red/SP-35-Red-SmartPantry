import 'dart:convert';

import 'package:flutter/material.dart';

import '../components.dart';
import '../grocery_store.dart';
import '../theme.dart';
import '../services/api_service.dart';

class GroceryListWidget extends StatefulWidget {
  const GroceryListWidget({super.key});

  static String routeName = 'GroceryList';
  static String routePath = '/groceryList';

  @override
  State<GroceryListWidget> createState() =>
      _GroceryListWidgetState();
}

class _GroceryListWidgetState extends State<GroceryListWidget> {
  final _newItemController = TextEditingController();
  final _store = GroceryStore();

  static const double _lowStockThreshold = 1.0;

  List<Map<String, dynamic>> _lowStockItems = [];
  bool _isLoadingPantry = true;
  String? _pantryError;

  @override
  void initState() {
    super.initState();
    _store.load();
    _loadLowStockItems();
  }

  @override
  void dispose() {
    _newItemController.dispose();
    _store.dispose();
    super.dispose();
  }

  // Retrieve pantry inventory and identify low-stock items.
  Future<void> _loadLowStockItems() async {
    if (!mounted) return;

    setState(() {
      _isLoadingPantry = true;
      _pantryError = null;
    });

    try {
      final response = await ApiService.getPantry();

      if (!mounted) return;

      if (response.statusCode != 200) {
        throw Exception(
          'Pantry request failed (${response.statusCode})',
        );
      }

      final data = jsonDecode(response.body) as List;

      final lowStock = data
          .cast<Map<String, dynamic>>()
          .where((item) {
            final quantity = double.tryParse(
              item['quantity'].toString(),
            );

            return quantity != null &&
                quantity <= _lowStockThreshold;
          })
          .toList();

      lowStock.sort((a, b) {
        final aQty =
            double.tryParse(a['quantity'].toString()) ?? 0;
        final bQty =
            double.tryParse(b['quantity'].toString()) ?? 0;

        return aQty.compareTo(bQty);
      });

      setState(() {
        _lowStockItems = lowStock;
        _isLoadingPantry = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _pantryError = 'Unable to load pantry items';
        _isLoadingPantry = false;
      });

      debugPrint('Low-stock error: $e');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // Add an item manually.
  Future<void> _addFromField() async {
    if (_store.isBusy) return;

    final name = _newItemController.text.trim();

    if (name.isEmpty) {
      _showMessage('Enter an item name first');
      return;
    }

    if (_store.contains(name)) {
      _showMessage('$name is already on your list');
      return;
    }

    final success = await _store.add(name);

    if (!mounted) return;

    if (success) {
      _newItemController.clear();
      _showMessage('$name added to grocery list');
    } else {
      _showMessage(
        _store.error ?? 'Unable to add grocery item',
      );
    }
  }

  // Add a low-stock pantry item to the grocery list.
  Future<void> _addLowStockItem(
    Map<String, dynamic> item,
  ) async {
    if (_store.isBusy) return;

    final name = item['foodName']?.toString() ?? '';

    if (name.isEmpty) return;

    if (_store.contains(name)) {
      _showMessage('$name is already on your list');
      return;
    }

    final success = await _store.add(name);

    if (!mounted) return;

    if (success) {
      _showMessage('$name added to grocery list');
    } else {
      _showMessage(
        _store.error ?? 'Unable to add grocery item',
      );
    }
  }

  Future<void> _confirmClearAll() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear Grocery List?'),
        content: const Text(
          'All items will be removed from your grocery list.',
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, true),
            child: const Text('Clear All'),
          ),
        ],
      ),
    );

    if (!mounted) return;

    if (confirmed == true) {
      final success = await _store.clearAll();

      if (!mounted) return;

      _showMessage(
        success
            ? 'Grocery list cleared'
            : _store.error ?? 'Unable to clear grocery list',
      );
    }
  }

  String _formatQuantity(dynamic value) {
    final quantity = double.tryParse(value.toString());

    if (quantity == null) return value.toString();

    if (quantity == quantity.roundToDouble()) {
      return quantity.toInt().toString();
    }

    return quantity.toString();
  }

  Widget _buildLowStockSection(BuildContext context) {
    if (_isLoadingPantry) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_pantryError != null) {
      return Column(
        children: [
          const SizedBox(height: 16),
          Text(_pantryError!),
          TextButton(
            onPressed: _loadLowStockItems,
            child: const Text('Retry'),
          ),
        ],
      );
    }

    if (_lowStockItems.isEmpty) {
      return const EmptyState(
        icon: Icons.inventory_2_outlined,
        title: 'Nothing running low',
        message:
            'Pantry items that are almost gone will show here.',
      );
    }

    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      children: [
        for (final item in _lowStockItems)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: OutlinedCard(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  const Icon(
                    Icons.inventory_2_outlined,
                    color: Colors.orange,
                    size: 30,
                  ),
                  const SizedBox(width: 12),

                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Text(
                          item['foodName']?.toString() ??
                              'Unknown item',
                          style: textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${_formatQuantity(item['quantity'])} '
                          '${item['unit'] ?? ''} remaining',
                          style: textTheme.bodySmall?.copyWith(
                            color: Colors.orange.shade800,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),

                  if (_store.contains(
                    item['foodName']?.toString() ?? '',
                  ))
                    Icon(
                      Icons.check_circle_rounded,
                      color: colors.primary,
                    )
                  else
                    IconButton.filled(
                      tooltip: 'Add to grocery list',
                      icon: const Icon(Icons.add_rounded),
                      onPressed: _store.isBusy
                          ? null
                          : () => _addLowStockItem(item),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _store,
      builder: _buildPage,
    );
  }

  Widget _buildPage(BuildContext context, Widget? _) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final items = _store.items;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: offWhite,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PageHeader(
                title: 'Grocery List',
                trailing: PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert_rounded),
                  onSelected: (value) {
                    if (value == 'refresh') {
                      _loadLowStockItems();
                    } else if (value == 'refresh_grocery') {
                      _store.load();
                    } else if (value == 'clear') {
                      _confirmClearAll();
                    }
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: 'refresh_grocery',
                      enabled: !_store.isBusy,
                      child: const Text('Refresh Grocery List'),
                    ),
                    PopupMenuItem(
                      value: 'refresh',
                      enabled: !_isLoadingPantry,
                      child: const Text('Refresh Pantry Suggestions'),
                    ),
                    PopupMenuItem(
                      value: 'clear',
                      enabled: !_store.isBusy && items.isNotEmpty,
                      child: const Text('Clear Grocery List'),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(24),
                  children: [
                    TintedCard(
                      radius: 32,
                      child: Column(
                        children: [
                          Text(
                            'Need something else?',
                            style: textTheme.titleSmall?.copyWith(
                              color: colors.secondary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _newItemController,
                                  textCapitalization:
                                      TextCapitalization.sentences,
                                  onSubmitted: (_) =>
                                      _addFromField(),
                                  decoration: appInputDecoration(
                                    context,
                                    hint: 'Enter item name...',
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              IconButton.filled(
                                tooltip: 'Add item',
                                icon: const Icon(Icons.add_rounded),
                                onPressed: _store.isBusy ? null : _addFromField,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    SectionTitle(
                      'Current Items',
                      trailing: Text(
                        '${items.length} '
                        '${items.length == 1 ? 'item' : 'items'}',
                        style: textTheme.labelMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ),

                    if (_store.isBusy)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: LinearProgressIndicator(),
                      ),

                  if (_store.error != null && !_store.isBusy)
                    Column(
                      children: [
                        Text(_store.error!),
                        TextButton(
                          onPressed: () => _store.load(),
                          child: const Text('Refresh Grocery List'),
                        ),
                      ],
                    ),

                  if (items.isEmpty &&
                      !_store.isBusy &&
                      _store.error == null)
                    const EmptyState(
                      icon: Icons.shopping_cart_outlined,
                      title: 'Your list is empty',
                      message: 'Add something you need above.',
                    ),

                    for (final item in items)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: _GroceryItemRow(
                          item: item,
                          onChanged: (done) async {
                            if (_store.isBusy) return;

                            final success = await _store.setDone(item, done);

                            if (!mounted) return;

                            if (!success) {
                              _showMessage(
                                _store.error ?? 'Unable to update item',
                              );
                            }
                          },
                          onDelete: () async {
                            if (_store.isBusy) return;

                            final success = await _store.remove(item);

                            if (!mounted) return;

                            _showMessage(
                              success
                                  ? '${item.name} removed from list'
                                  : _store.error ?? 'Unable to remove item',
                            );
                          },
                        ),
                      ),

                    const SizedBox(height: 24),

                    SectionTitle(
                      'Running Low in Pantry',
                      trailing: IconButton(
                        tooltip: 'Refresh low-stock items',
                        icon: const Icon(Icons.refresh_rounded),
                        onPressed: _isLoadingPantry
                            ? null
                            : _loadLowStockItems,
                      ),
                    ),

                    _buildLowStockSection(context),
                  ],
                ),
              ),
              PageFooter(
                child: AppButton(
                  label: 'Clear Completed Items',
                  icon: Icons.delete_sweep_rounded,
                  variant: ButtonVariant.secondary,
                  onPressed: !_store.isBusy && items.any((i) => i.done)
                      ? () async {
                          final success = await _store.clearCompleted();
                          if (!mounted) return;
                          _showMessage(
                            success
                                ? 'Completed items cleared'
                                : _store.error ?? 'Unable to clear items',
                          );
                        }
                      : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GroceryItemRow extends StatelessWidget {
  const _GroceryItemRow({
    required this.item,
    required this.onChanged,
    required this.onDelete,
  });

  final GroceryItem item;
  final ValueChanged<bool> onChanged;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final strike = item.done
        ? const TextStyle(
            decoration: TextDecoration.lineThrough,
          )
        : null;

    return OutlinedCard(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 4,
      ),
      onTap: () => onChanged(!item.done),
      child: Row(
        children: [
          Checkbox(
            value: item.done,
            onChanged: (v) => onChanged(v ?? false),
          ),

          Expanded(
            child: Text(
              item.name,
              style: textTheme.bodyLarge
                  ?.copyWith(fontWeight: FontWeight.w600)
                  .merge(strike),
            ),
          ),

          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Text(
              item.quantity,
              style: textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ),

          IconButton(
            tooltip: 'Remove item',
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}
