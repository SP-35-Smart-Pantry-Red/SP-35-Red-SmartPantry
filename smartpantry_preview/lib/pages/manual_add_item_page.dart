// Preview of the FlutterFlow "ManualAddItem" page (ManualAddItem.dart).
// The FieldGroupChild widgets aren't in the repo; they're recreated as a text
// field, number field, date picker and category dropdown.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../components.dart';
import '../grocery_store.dart';
import '../theme.dart';
import 'index.dart';

class ManualAddItemWidget extends StatefulWidget {
  const ManualAddItemWidget({super.key});

  static String routeName = 'ManualAddItem';
  static String routePath = '/manualAddItem';

  @override
  State<ManualAddItemWidget> createState() => _ManualAddItemWidgetState();
}

class _ManualAddItemWidgetState extends State<ManualAddItemWidget> {
  static const _categories = [
    'Dairy',
    'Produce',
    'Meat & Seafood',
    'Bakery',
    'Pantry Staples',
    'Frozen',
    'Beverages',
    'Other',
  ];

  final _nameController = TextEditingController();
  final _quantityController = TextEditingController();
  final _unitController = TextEditingController();
  final _expiryController = TextEditingController();
  String? _category;
  String? _nameError;

  @override
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();
    _unitController.dispose();
    _expiryController.dispose();
    super.dispose();
  }

  Future<void> _pickExpiry() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: now.add(const Duration(days: 365 * 5)),
    );
    if (picked != null && mounted) {
      _expiryController.text = MaterialLocalizations.of(context)
          .formatMediumDate(picked);
    }
  }

  // Validates the name, adds the item to the shared grocery list, shows a
  // confirmation snackbar and clears the form.
  void _addItem() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _nameError = 'Please enter an item name');
      return;
    }
    final qty = _quantityController.text.trim();
    final unit = _unitController.text.trim();
    final quantity = [
      qty.isEmpty ? '1' : qty,
      unit,
    ].where((s) => s.isNotEmpty).join(' ');

    GroceryStore.instance.add(name, quantity: quantity);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Added $name to your grocery list'),
        action: SnackBarAction(
          label: 'View',
          onPressed: () => context.pushNamed(GroceryListWidget.routeName),
        ),
      ),
    );
    setState(() {
      _nameError = null;
      _category = null;
      _nameController.clear();
      _quantityController.clear();
      _unitController.clear();
      _expiryController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    // Any touch on the page dismisses the "Added ..." notification. A
    // Listener sees every tap, even ones a button or text field handles.
    return Listener(
      onPointerDown: (_) => ScaffoldMessenger.of(context).hideCurrentSnackBar(),
      child: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Scaffold(
          backgroundColor: offWhite,
          body: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const PageHeader(title: 'Add Item Manually'),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(24),
                    children: [
                      TintedCard(
                        child: Row(
                          children: [
                            IconBadge(
                              Icons.inventory_2_rounded,
                              circle: true,
                              background: colors.primary,
                              foreground: colors.onPrimary,
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Pantry Details',
                                    style: textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Enter the item details below to update your inventory.',
                                    style: textTheme.bodySmall?.copyWith(
                                      color: colors.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      LabeledField(
                        label: 'Item Name',
                        child: TextField(
                          controller: _nameController,
                          textCapitalization: TextCapitalization.words,
                          onChanged: (_) {
                            if (_nameError != null) {
                              setState(() => _nameError = null);
                            }
                          },
                          decoration: appInputDecoration(
                            context,
                            hint: 'e.g. Whole Milk',
                          ).copyWith(errorText: _nameError),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          Expanded(
                            child: LabeledField(
                              label: 'Quantity',
                              child: TextField(
                                controller: _quantityController,
                                keyboardType: TextInputType.number,
                                decoration: appInputDecoration(
                                  context,
                                  hint: '1',
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: LabeledField(
                              label: 'Unit',
                              child: TextField(
                                controller: _unitController,
                                decoration: appInputDecoration(
                                  context,
                                  hint: 'Gallon',
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      LabeledField(
                        label: 'Expiration Date',
                        child: TextField(
                          controller: _expiryController,
                          readOnly: true,
                          onTap: _pickExpiry,
                          decoration: appInputDecoration(
                            context,
                            hint: 'Select a date',
                            suffixIcon: const Icon(
                              Icons.calendar_today_rounded,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      LabeledField(
                        label: 'Category',
                        child: DropdownButtonFormField<String>(
                          // Keyed on the value so clearing the form also resets
                          // the dropdown.
                          key: ValueKey(_category),
                          initialValue: _category,
                          decoration: appInputDecoration(
                            context,
                            hint: 'Choose one',
                          ),
                          items: [
                            for (final c in _categories)
                              DropdownMenuItem(value: c, child: Text(c)),
                          ],
                          onChanged: (v) => setState(() => _category = v),
                        ),
                      ),
                      const SizedBox(height: 24),
                      AppButton(
                        label: 'Add to Pantry',
                        icon: Icons.check_circle_rounded,
                        size: ButtonSize.large,
                        onPressed: _addItem,
                      ),
                      const SizedBox(height: 24),
                      AppButton(
                        label: 'Switch to Barcode Scanner',
                        variant: ButtonVariant.ghost,
                        onPressed: () => context.pushReplacementNamed(
                          ScanPantryItemWidget.routeName,
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
