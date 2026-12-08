// Preview of the FlutterFlow "ViewInventory" page (ViewInventory.dart).
// Pantry items will come from the database; until then the list is empty.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../components.dart';
import '../theme.dart';
import 'index.dart';

import 'dart:convert';
import '../services/api_service.dart';

class ViewInventoryWidget extends StatefulWidget {
  const ViewInventoryWidget({super.key});

  static String routeName = 'ViewInventory';
  static String routePath = '/viewInventory';

  @override
  State<ViewInventoryWidget> createState() =>
      _ViewInventoryWidgetState();
}

class _ViewInventoryWidgetState
    extends State<ViewInventoryWidget> {

  List<Map<String, dynamic>> _items = [];
  bool _isLoading = true;
  String? _error;
  bool _isProcessing = false;

  bool _isSearching = false;
  String _searchQuery = '';
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadPantry();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadPantry() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final response = await ApiService.getPantry();

      if (!mounted) return;

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);

        setState(() {
          _items = data.cast<Map<String, dynamic>>();
          _isLoading = false;
        });
      } else {
        setState(() {
          _error =
              'Failed to load pantry (${response.statusCode})';
          _isLoading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }


  Future<void> _deleteItem(Map<String, dynamic> item) async {
    if (_isProcessing) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Item'),
        content: Text(
          'Are you sure you want to remove '
          '${item['foodName']} from your pantry?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(
              foregroundColor: Colors.red,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true || _isProcessing) return;

    setState(() => _isProcessing = true);

    try {
      final response = await ApiService.deletePantryItem(
        item['itemId'] as int,
      );

      if (!mounted) return;

      if (response.statusCode == 204) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${item['foodName']} removed from pantry',
            ),
          ),
        );

        await _loadPantry();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Failed to delete item (${response.statusCode})',
            ),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error deleting item: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }


  Future<void> _editItem(Map<String, dynamic> item) async {
    if (_isProcessing) return;

    String name = item['foodName']?.toString() ?? '';
    String quantityText = item['quantity']?.toString() ?? '';
    String unit = item['unit']?.toString() ?? '';

    DateTime? expirationDate = DateTime.tryParse(
      item['expirationDate']?.toString() ?? '',
    );

    final formKey = GlobalKey<FormState>();

    final updated = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: const Text('Edit Pantry Item'),
            content: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      initialValue: name,
                      decoration: const InputDecoration(
                        labelText: 'Item Name',
                      ),
                      onChanged: (value) => name = value,
                      validator: (value) {
                        final text = value?.trim() ?? '';
                        if (text.isEmpty || text.length > 255) {
                          return 'Enter a valid item name';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),

                    TextFormField(
                      initialValue: quantityText,
                      decoration: const InputDecoration(
                        labelText: 'Quantity',
                      ),
                      keyboardType:
                          const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      onChanged: (value) => quantityText = value,
                      validator: (value) {
                        final text = value?.trim() ?? '';
                        final valid = RegExp(
                          r'^\d{1,8}(\.\d{1,2})?$',
                        ).hasMatch(text);

                        if (!valid) {
                          return 'Enter a valid quantity';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),

                    TextFormField(
                      initialValue: unit,
                      decoration: const InputDecoration(
                        labelText: 'Unit',
                      ),
                      onChanged: (value) => unit = value,
                      validator: (value) {
                        final text = value?.trim() ?? '';
                        if (text.isEmpty || text.length > 10) {
                          return 'Enter a unit (max 10 characters)';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Expiration Date'),
                      subtitle: Text(
                        expirationDate == null
                            ? 'Not specified'
                            : MaterialLocalizations.of(context)
                                .formatMediumDate(expirationDate!),
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.calendar_today),
                        onPressed: () async {
                          final now = DateTime.now();

                          final picked = await showDatePicker(
                            context: context,
                            initialDate: expirationDate ?? now,
                            firstDate: DateTime(1900),
                            lastDate: DateTime(2200),
                          );

                          if (picked != null && context.mounted) {
                            setDialogState(() {
                              expirationDate = picked;
                            });
                          }
                        },
                      ),
                    ),

                    if (expirationDate != null)
                      TextButton(
                        onPressed: () {
                          setDialogState(() {
                            expirationDate = null;
                          });
                        },
                        child: const Text('Clear Expiration Date'),
                      ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () =>
                    Navigator.pop(dialogContext, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () {
                  if (formKey.currentState!.validate()) {
                    Navigator.pop(dialogContext, true);
                  }
                },
                child: const Text('Save Changes'),
              ),
            ],
          );
        },
      ),
    );

    if (!mounted || updated != true || _isProcessing) return;

    setState(() => _isProcessing = true);

    try {
      final response = await ApiService.updatePantryItem(
        itemId: item['itemId'] as int,
        productId: item['productId'] as int?,
        foodName: name.trim(),
        quantity: double.parse(quantityText.trim()),
        unit: unit.trim(),
        expirationDate:
            expirationDate?.toIso8601String().split('T').first,
      );

      if (!mounted) return;

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Pantry item updated successfully'),
          ),
        );

        await _loadPantry();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Failed to update item (${response.statusCode})',
            ),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error updating item: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }


  Widget _buildInventory() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(_error!),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadPantry,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (_items.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(24),
        children: const [
          EmptyState(
            icon: Icons.inventory_2_outlined,
            title: 'Your pantry is empty',
            message: 'Scan or add items to start tracking them.',
          ),
        ],
      );
    }

    final query = _searchQuery.trim().toLowerCase();
      final filteredItems = _items.where((item) {
        final name =
            item['foodName']?.toString().toLowerCase() ?? '';

        final category =
            item['category']?.toString().toLowerCase() ?? '';

        final barcode =
            item['barcode']?.toString() ?? '';

        return name.contains(query) ||
            category.contains(query) ||
            barcode.contains(query);
      }).toList();

      if (filteredItems.isEmpty) {
        return const Center(
          child: EmptyState(
            icon: Icons.search_off_rounded,
            title: 'No matching items',
            message: 'Try a different search term.',
          ),
        );
      }

    return RefreshIndicator(
      onRefresh: _loadPantry,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        itemCount: filteredItems.length,
        itemBuilder: (context, index) {
          final item = filteredItems[index];

          return Card(
            child: ListTile(
              leading: const Icon(
                Icons.inventory_2_outlined,
              ),
              title: Text(
                item['foodName']?.toString() ?? 'Unknown item',
              ),
              subtitle: Text(
                'Quantity: ${item['quantity']} ${item['unit']}\n'
                'Expires: ${item['expirationDate'] ?? 'Not specified'}',
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Edit Item',
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: _isProcessing
                        ? null
                        : () => _editItem(item),
                  ),
                  IconButton(
                    tooltip: 'Delete Item',
                    icon: const Icon(
                      Icons.delete_outline,
                      color: Colors.red,
                    ),
                    onPressed: _isProcessing
                        ? null
                        : () => _deleteItem(item),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: offWhite,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PageHeader(
              title: 'My Pantry',
              trailing: IconButton(
                icon: Icon(
                  _isSearching
                      ? Icons.close_rounded
                      : Icons.search_rounded,
                ),
                tooltip: _isSearching ? 'Close Search' : 'Search Pantry',
                onPressed: () {
                  setState(() {
                    _isSearching = !_isSearching;

                    if (!_isSearching) {
                      _searchController.clear();
                      _searchQuery = '';
                    }
                  });
                },
              ),
            ),
            if (_isSearching)
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
                child: TextField(
                  controller: _searchController,
                  autofocus: true,
                  decoration: appInputDecoration(
                    context,
                    hint: 'Search your pantry...',
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.clear_rounded),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _searchQuery = '');
                      },
                    ),
                  ),
                  onChanged: (value) {
                    setState(() => _searchQuery = value);
                  },
                ),
              ),
            Expanded(
              child: _buildInventory(),
            ),
            PageFooter(
              child: Row(
                children: [
                  Expanded(
                    child: AppButton(
                      label: 'Manual Add Item',
                      icon: Icons.add_rounded,
                      variant: ButtonVariant.outline,
                      onPressed: () async {
                        await context.pushNamed(
                          ManualAddItemWidget.routeName,
                        );
                        if (mounted) {
                          _loadPantry();
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                          color: colors.primary30,
                        ),
                      ],
                    ),
                    child: IconButton.filled(
                      tooltip: 'Scan Pantry Item',
                      iconSize: 28,
                      constraints: const BoxConstraints.tightFor(
                        width: 56,
                        height: 56,
                      ),
                      icon: const Icon(
                        Icons.qr_code_scanner_rounded,
                      ),
                      onPressed: () async {
                        await context.pushNamed(
                          ScanPantryItemWidget.routeName,
                        );
                        if (mounted) {
                          _loadPantry();
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
