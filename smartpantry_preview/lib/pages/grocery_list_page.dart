// Preview of the FlutterFlow "GroceryList" page (GroceryList.dart, with the
// Recipe-suggestion/Grocery-list branch's background color). Until the
// database is connected the list starts empty and lives only in memory: add
// items, check them off, clear completed ones.
import 'package:flutter/material.dart';

import '../components.dart';

class GroceryListWidget extends StatefulWidget {
  const GroceryListWidget({super.key});

  static String routeName = 'GroceryList';
  static String routePath = '/groceryList';

  @override
  State<GroceryListWidget> createState() => _GroceryListWidgetState();
}

class _GroceryItem {
  _GroceryItem(this.name, this.quantity);

  final String name;
  final String quantity;
  bool done = false;
}

class _GroceryListWidgetState extends State<GroceryListWidget> {
  final _newItemController = TextEditingController();
  final _items = <_GroceryItem>[];

  @override
  void dispose() {
    _newItemController.dispose();
    super.dispose();
  }

  void _addFromField() {
    final name = _newItemController.text.trim();
    _newItemController.clear();
    if (name.isEmpty) return;
    setState(() => _items.add(_GroceryItem(name, '1')));
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: colors.surface,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PageHeader(
                title: 'Grocery List',
                // No action in the original.
                trailing: IconButton(
                  icon: const Icon(Icons.more_vert_rounded),
                  onPressed: () {},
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
                                  onSubmitted: (_) => _addFromField(),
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
                                onPressed: _addFromField,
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
                        '${_items.length} ${_items.length == 1 ? 'item' : 'items'}',
                        style: textTheme.labelMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                    if (_items.isEmpty)
                      const EmptyState(
                        icon: Icons.shopping_cart_outlined,
                        title: 'Your list is empty',
                        message: 'Add something you need above.',
                      ),
                    for (final item in _items)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: _GroceryItemRow(
                          item: item,
                          onChanged: (done) => setState(() => item.done = done),
                        ),
                      ),
                    const SizedBox(height: 24),
                    const SectionTitle('Running Low in Pantry'),
                    const EmptyState(
                      icon: Icons.inventory_2_outlined,
                      title: 'Nothing running low',
                      message:
                          'Pantry items that are almost gone will show here.',
                    ),
                  ],
                ),
              ),
              PageFooter(
                child: AppButton(
                  label: 'Clear Completed Items',
                  icon: Icons.delete_sweep_rounded,
                  variant: ButtonVariant.secondary,
                  onPressed: _items.any((i) => i.done)
                      ? () => setState(() => _items.removeWhere((i) => i.done))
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

/// Stand-in for FlutterFlow's GroceryItemWidget component.
class _GroceryItemRow extends StatelessWidget {
  const _GroceryItemRow({required this.item, required this.onChanged});

  final _GroceryItem item;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final strike = item.done
        ? const TextStyle(decoration: TextDecoration.lineThrough)
        : null;

    return OutlinedCard(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      onTap: () => onChanged(!item.done),
      child: Row(
        children: [
          Checkbox(value: item.done, onChanged: (v) => onChanged(v ?? false)),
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
        ],
      ),
    );
  }
}
