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

  @override
  void initState() {
    super.initState();
    _loadPantry();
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

    return RefreshIndicator(
      onRefresh: _loadPantry,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        itemCount: _items.length,
        itemBuilder: (context, index) {
          final item = _items[index];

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
                icon: const Icon(Icons.search_rounded),
                onPressed: () {},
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
