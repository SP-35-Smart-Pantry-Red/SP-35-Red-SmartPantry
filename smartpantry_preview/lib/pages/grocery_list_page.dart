// Preview of the FlutterFlow "GroceryList" page (GroceryList.dart, with the
// Recipe-suggestion/Grocery-list branch's background color). The list works
// locally: add items, check them off, clear completed ones.
import 'package:flutter/material.dart';

import '../components.dart';
import '../theme.dart';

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
  final _items = [
    _GroceryItem('Organic Whole Milk', '2 Gallons'),
    _GroceryItem('Avocados', '4 count'),
    _GroceryItem('Sourdough Bread', '1 loaf'),
    _GroceryItem('Greek Yogurt', '32 oz'),
  ];
  bool _oliveOilAdded = false;

  @override
  void dispose() {
    _newItemController.dispose();
    super.dispose();
  }

  void _addItem(String name, [String quantity = '1']) {
    if (name.trim().isEmpty) return;
    setState(() => _items.add(_GroceryItem(name.trim(), quantity)));
  }

  void _addFromField() {
    _addItem(_newItemController.text);
    _newItemController.clear();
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
                        '${_items.length} items',
                        style: textTheme.labelMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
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
                    const SizedBox(height: 12),
                    OutlinedCard(
                      radius: 24,
                      child: Row(
                        children: [
                          IconBadge(
                            Icons.warning_amber_rounded,
                            background: StatusColors.error.withValues(
                              alpha: 0.15,
                            ),
                            foreground: StatusColors.error,
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Olive Oil',
                                  style: textTheme.bodyLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  'Only 10% remaining',
                                  style: textTheme.bodySmall?.copyWith(
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          AppButton(
                            label: _oliveOilAdded ? 'Added' : 'Add',
                            variant: ButtonVariant.outline,
                            size: ButtonSize.small,
                            fullWidth: false,
                            onPressed: _oliveOilAdded
                                ? null
                                : () {
                                    _addItem('Olive Oil', '1 bottle');
                                    setState(() => _oliveOilAdded = true);
                                  },
                          ),
                        ],
                      ),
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
