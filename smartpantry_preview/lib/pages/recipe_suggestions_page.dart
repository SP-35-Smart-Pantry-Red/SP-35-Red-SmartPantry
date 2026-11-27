// Preview of the FlutterFlow "RecipeSuggestions" page (RecipeSuggestions.dart,
// with the Recipe-suggestion/Grocery-list branch's background color).
import 'package:flutter/material.dart';

import '../components.dart';

class RecipeSuggestionsWidget extends StatelessWidget {
  const RecipeSuggestionsWidget({super.key});

  static String routeName = 'RecipeSuggestions';
  static String routePath = '/recipeSuggestions';

  static const _img = 'https://dimg.dreamflow.cloud/v1/image/';
  static const _recipes = [
    _Recipe(
      'Hearty Vegetable Stew',
      '45 min',
      '100% Match',
      '${_img}rustic%20vegetable%20stew%20in%20a%20ceramic%20bowl',
    ),
    _Recipe(
      'Garlic Butter Pasta',
      '15 min',
      '95% Match',
      '${_img}creamy%20pasta%20with%20herbs%20and%20garlic',
    ),
    _Recipe(
      'Quinoa Power Bowl',
      '20 min',
      '90% Match',
      '${_img}colorful%20quinoa%20bowl%20with%20roasted%20chickpeas',
    ),
    _Recipe(
      'Tomato Basil Soup',
      '30 min',
      '100% Match',
      '${_img}smooth%20tomato%20soup%20with%20fresh%20basil',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: colors.surface,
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
                                'You have ingredients for 12 recipes',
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
                  for (final recipe in _recipes)
                    Padding(
                      padding: const EdgeInsets.only(top: 16),
                      child: _RecipeCard(recipe),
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

class _Recipe {
  const _Recipe(this.title, this.time, this.matchScore, this.imageUrl);

  final String title;
  final String time;
  final String matchScore;
  final String imageUrl;
}

/// Stand-in for FlutterFlow's RecipeCardWidget component.
class _RecipeCard extends StatelessWidget {
  const _RecipeCard(this.recipe);

  final _Recipe recipe;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return OutlinedCard(
      radius: 24,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Stack(
            children: [
              NetworkThumb(
                recipe.imageUrl,
                height: 160,
                radius: 0,
                fallbackIcon: Icons.restaurant_rounded,
              ),
              Positioned(
                top: 12,
                left: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: colors.primary,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    recipe.matchScore,
                    style: textTheme.labelSmall?.copyWith(
                      color: colors.onPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    recipe.title,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Icon(
                  Icons.schedule_rounded,
                  size: 16,
                  color: colors.onSurfaceVariant,
                ),
                const SizedBox(width: 4),
                Text(
                  recipe.time,
                  style: textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
