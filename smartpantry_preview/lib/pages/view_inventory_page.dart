// Preview of the FlutterFlow "ViewInventory" page (ViewInventory.dart).
// Sample items match the original; InventoryItemWidget is recreated below.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../components.dart';
import '../theme.dart';
import 'index.dart';

class ViewInventoryWidget extends StatelessWidget {
  const ViewInventoryWidget({super.key});

  static String routeName = 'ViewInventory';
  static String routePath = '/viewInventory';

  static const _expiringSoon = [
    _Item(
      'Whole Milk',
      '1/2 Gallon',
      'In 2 days',
      Icons.water_drop_rounded,
      StatusColors.error,
    ),
    _Item(
      'Greek Yogurt',
      '24 oz',
      'In 3 days',
      Icons.bakery_dining_rounded,
      StatusColors.error,
    ),
  ];

  static const _freshAndPantry = [
    _Item(
      'Organic Spinach',
      '1 Bag',
      'In 5 days',
      Icons.eco_rounded,
      StatusColors.warning,
    ),
    _Item(
      'Avocados',
      '3 units',
      'In 6 days',
      Icons.egg_alt_rounded,
      StatusColors.warning,
    ),
    _Item(
      'Chicken Breast',
      '1.2 lbs',
      'In 8 days',
      Icons.restaurant_rounded,
      StatusColors.success,
    ),
    _Item(
      'Almond Butter',
      '1 Jar',
      'Oct 12',
      Icons.kitchen_rounded,
      StatusColors.success,
    ),
    _Item(
      'Quinoa',
      '2 lbs',
      'Dec 20',
      Icons.grain_rounded,
      StatusColors.success,
    ),
    _Item(
      'Olive Oil',
      '500ml',
      'Jan 15',
      Icons.opacity_rounded,
      StatusColors.success,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colors.surfaceContainerLow,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PageHeader(
              title: 'My Pantry',
              // No action in the original.
              trailing: IconButton(
                icon: const Icon(Icons.search_rounded),
                onPressed: () {},
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  const SectionTitle(
                    'Expiring Soon',
                    icon: Icons.warning_amber_rounded,
                  ),
                  for (final item in _expiringSoon) _InventoryItem(item),
                  Divider(height: 48, color: colors.outlineVariant),
                  SectionTitle(
                    'Fresh & Pantry',
                    color: colors.onSurfaceVariant,
                  ),
                  for (final item in _freshAndPantry) _InventoryItem(item),
                ],
              ),
            ),
            PageFooter(
              child: Row(
                children: [
                  Expanded(
                    child: AppButton(
                      label: 'Manual Add Item',
                      icon: Icons.add_rounded,
                      variant: ButtonVariant.outline,
                      onPressed: () =>
                          context.pushNamed(ManualAddItemWidget.routeName),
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
                      icon: const Icon(Icons.qr_code_scanner_rounded),
                      onPressed: () =>
                          context.pushNamed(ScanPantryItemWidget.routeName),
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

class _Item {
  const _Item(this.name, this.qty, this.expiry, this.icon, this.statusColor);

  final String name;
  final String qty;
  final String expiry;
  final IconData icon;
  final Color statusColor;
}

/// Stand-in for FlutterFlow's InventoryItemWidget component.
class _InventoryItem extends StatelessWidget {
  const _InventoryItem(this.item);

  final _Item item;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: OutlinedCard(
        radius: 12,
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            IconBadge(item.icon, size: 44),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    item.qty,
                    style: textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: item.statusColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                item.expiry,
                style: textTheme.labelSmall?.copyWith(
                  color: item.statusColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
