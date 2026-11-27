// Preview of the FlutterFlow "ManualAddItem" page (ManualAddItem.dart).
// The FieldGroupChild widgets aren't in the repo; they're recreated as a text
// field, number field, date picker and category dropdown.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../components.dart';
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

  final _expiryController = TextEditingController();

  @override
  void dispose() {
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

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: colors.surfaceContainerLow,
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
                        textCapitalization: TextCapitalization.words,
                        decoration: appInputDecoration(
                          context,
                          hint: 'e.g. Whole Milk',
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: LabeledField(
                            label: 'Quantity',
                            child: TextField(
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
                          suffixIcon: const Icon(Icons.calendar_today_rounded),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    LabeledField(
                      label: 'Category',
                      child: DropdownButtonFormField<String>(
                        decoration: appInputDecoration(
                          context,
                          hint: 'Choose one',
                        ),
                        items: [
                          for (final c in _categories)
                            DropdownMenuItem(value: c, child: Text(c)),
                        ],
                        onChanged: (_) {},
                      ),
                    ),
                    const SizedBox(height: 24),
                    // No save action in the original yet.
                    AppButton(
                      label: 'Add to Pantry',
                      icon: Icons.check_circle_rounded,
                      size: ButtonSize.large,
                      onPressed: () {},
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
    );
  }
}
