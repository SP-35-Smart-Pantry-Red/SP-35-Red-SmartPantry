// Preview of the FlutterFlow "RecipeSuggestions" page (RecipeSuggestions.dart,
// with the Recipe-suggestion/Grocery-list branch's background color).
// Recipes will come from the database; until then the list is empty.
import 'package:flutter/material.dart';

import '../components.dart';
import '../theme.dart';

class RecipeSuggestionsWidget extends StatelessWidget {
  const RecipeSuggestionsWidget({super.key});

  static String routeName = 'RecipeSuggestions';
  static String routePath = '/recipeSuggestions';

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: eggshellWhite,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PageHeader(
              title: 'Recipe Suggestions',
              // No action in the original.
              trailing: IconButton(
                icon: const Icon(Icons.tune_rounded),
                onPressed: () {},
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  TintedCard(
                    child: Row(
                      children: [
                        IconBadge(
                          Icons.restaurant_menu_rounded,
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
                                'Ready to cook!',
                                style: textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                'Add items to your pantry to see recipes you can make',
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
                  SectionTitle(
                    'Recommended for You',
                    // No action in the original.
                    trailing: TextButton(
                      onPressed: () {},
                      child: const Text('See All'),
                    ),
                  ),
                  const EmptyState(
                    icon: Icons.restaurant_rounded,
                    title: 'No recipes yet',
                    message:
                        'Suggestions based on your pantry will show up here.',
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
