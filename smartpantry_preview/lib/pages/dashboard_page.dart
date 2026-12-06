// Preview of the FlutterFlow "Dashboard" page (Dashboard.dart).
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../auth_util.dart';
import '../components.dart';
import '../theme.dart';
import 'index.dart';

class DashboardWidget extends StatelessWidget {
  const DashboardWidget({super.key});

  static String routeName = 'Dashboard';
  static String routePath = '/dashboard';

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final navItems = [
      (
        Icons.qr_code_scanner_rounded,
        'Scan Pantry Item',
        ScanPantryItemWidget.routeName,
      ),
      (
        Icons.inventory_2_rounded,
        'View Inventory',
        ViewInventoryWidget.routeName,
      ),
      (
        Icons.restaurant_menu_rounded,
        'Recipe Suggestions',
        RecipeSuggestionsWidget.routeName,
      ),
      (
        Icons.shopping_cart_rounded,
        'Grocery List',
        GroceryListWidget.routeName,
      ),
      (
        Icons.person_outline_rounded,
        'Edit Profile',
        EditProfileWidget.routeName,
      ),
      (Icons.contact_support_rounded, 'Support Center', HelpScreen.routeName),
    ];

    return Scaffold(
      backgroundColor: offWhite,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hello,',
                      style: textTheme.titleMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 4),
                    ValueListenableBuilder(
                      valueListenable: displayNameNotifier,
                      builder: (context, name, _) => Text(
                        name.isEmpty ? '[Display Name]' : name,
                        style: textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    for (final (icon, label, route) in navItems)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: NavCard(
                          icon: icon,
                          label: label,
                          onTap: () => context.pushNamed(route),
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 40),
                child: AppButton(
                  label: 'Manual Add Item',
                  icon: Icons.add_rounded,
                  variant: ButtonVariant.outline,
                  onPressed: () =>
                      context.pushNamed(ManualAddItemWidget.routeName),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
