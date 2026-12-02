// Preview of the FlutterFlow "ViewInventory" page (ViewInventory.dart).
// Pantry items will come from the database; until then the list is empty.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../components.dart';
import '../theme.dart';
import 'index.dart';

class ViewInventoryWidget extends StatelessWidget {
  const ViewInventoryWidget({super.key});

  static String routeName = 'ViewInventory';
  static String routePath = '/viewInventory';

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
                children: const [
                  EmptyState(
                    icon: Icons.inventory_2_outlined,
                    title: 'Your pantry is empty',
                    message: 'Scan or add items to start tracking them.',
                  ),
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
