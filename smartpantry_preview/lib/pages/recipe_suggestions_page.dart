import 'dart:convert';

import 'package:flutter/material.dart';

import '../components.dart';
import '../theme.dart';
import '../services/api_service.dart';

class RecipeSuggestionsWidget extends StatefulWidget {
  const RecipeSuggestionsWidget({super.key});

  static String routeName = 'RecipeSuggestions';
  static String routePath = '/recipeSuggestions';

  @override
  State<RecipeSuggestionsWidget> createState() =>
      _RecipeSuggestionsWidgetState();
}

class _RecipeSuggestionsWidgetState
    extends State<RecipeSuggestionsWidget> {

  List<Map<String, dynamic>> _recipes = [];
  bool _isLoading = true;
  int? _loadingRecipeId;

  bool get _isLoadingDetails => _loadingRecipeId != null;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadRecipes();
  }

  Future<void> _loadRecipes() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final response =
          await ApiService.getRecipeSuggestions();

      if (!mounted) return;

      if (response.statusCode == 200) {
        final List<dynamic> data =
            jsonDecode(response.body);

        setState(() {
          _recipes = data.cast<Map<String, dynamic>>();
          _isLoading = false;
        });
      } else {
        setState(() {
          _error =
              'Failed to load recipes (${response.statusCode})';
          _isLoading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = 'Unable to retrieve recipe suggestions';
        _isLoading = false;
      });

      debugPrint('Recipe error: $e');
    }
  }

  List<String> _ingredientNames(dynamic ingredients) {
    if (ingredients is! List) return [];

    return ingredients
        .whereType<Map<String, dynamic>>()
        .map((item) => item['name']?.toString() ?? '')
        .where((name) => name.isNotEmpty)
        .toList();
  }

  String _ingredientText(List<String> ingredients) {
    return ingredients.isEmpty
        ? 'None'
        : ingredients.join(', ');
  }

  Future<void> _viewRecipe(
    Map<String, dynamic> recipe,
  ) async {
    if (_isLoadingDetails) return;

    setState(() => _loadingRecipeId = recipe['id'] as int);

    try {
      final response = await ApiService.getRecipeDetails(
        recipe['id'] as int,
      );

      if (!mounted) return;

      if (response.statusCode != 200) {
        throw Exception(
          'Recipe request failed (${response.statusCode})',
        );
      }

      final details =
          jsonDecode(response.body) as Map<String, dynamic>;

      final ingredients =
          details['extendedIngredients'] as List? ?? [];

      final analyzedInstructions =
          details['analyzedInstructions'] as List? ?? [];

      final steps = <String>[];

      for (final section in analyzedInstructions) {
        final sectionSteps = section['steps'] as List? ?? [];

        for (final step in sectionSteps) {
          final text = step['step']?.toString() ?? '';

          if (text.isNotEmpty) {
            steps.add(text);
          }
        }
      }

      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(
            details['title']?.toString() ?? 'Recipe',
          ),
          content: SizedBox(
            width: 500,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Ready in: '
                    '${details['readyInMinutes'] ?? 'Unknown'} minutes',
                  ),
                  Text(
                    'Servings: '
                    '${details['servings'] ?? 'Unknown'}',
                  ),
                  const SizedBox(height: 20),

                  const Text(
                    'Ingredients',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 8),

                  for (final ingredient in ingredients)
                    Padding(
                      padding: const EdgeInsets.only(
                        bottom: 6,
                      ),
                      child: Text(
                        '• ${ingredient['original'] ?? ingredient['name']}',
                      ),
                    ),

                  const SizedBox(height: 20),

                  const Text(
                    'Instructions',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 8),

                  if (steps.isEmpty)
                    const Text(
                      'Step-by-step instructions are unavailable.',
                    ),

                  for (int i = 0; i < steps.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(
                        bottom: 12,
                      ),
                      child: Text('${i + 1}. ${steps[i]}'),
                    ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.pop(dialogContext),
              child: const Text('Close'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to load recipe: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _loadingRecipeId = null);
      }
    }
  }

  Widget _buildRecipeCard(
    Map<String, dynamic> recipe,
  ) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final title =
        recipe['title']?.toString() ?? 'Unknown Recipe';

    final image = recipe['image']
        ?.toString()
        .replaceFirst('312x231', '636x393');

    final used =
        (recipe['usedIngredientCount'] as num?)?.toInt() ?? 0;

    final missing =
        (recipe['missedIngredientCount'] as num?)?.toInt() ?? 0;

    final total = used + missing;

    final match = total == 0 ? 0.0 : used / total;

    final usedIngredients =
        _ingredientNames(recipe['usedIngredients']);

    final missedIngredients =
        _ingredientNames(recipe['missedIngredients']);

    return Card(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (image != null && image.isNotEmpty)
            if (image != null && image.isNotEmpty)
            Image.network(
              image,
              height: 180,
              width: double.infinity,
              fit: BoxFit.contain,
              webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
              errorBuilder: (context, error, stackTrace) {
                debugPrint('Recipe image failed: $image');
                debugPrint('Image error: $error');

                return const SizedBox(
                  height: 180,
                  child: Center(
                    child: Icon(
                      Icons.restaurant_rounded,
                      size: 48,
                    ),
                  ),
                );
              },
            ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 12),

                LinearProgressIndicator(
                  value: match,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(8),
                ),

                const SizedBox(height: 8),

                Text(
                  '$used of $total ingredients matched',
                  style: TextStyle(
                    color: colors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 12),

                Text(
                  'In your pantry: '
                  '${_ingredientText(usedIngredients)}',
                  style: textTheme.bodyMedium,
                ),

                const SizedBox(height: 8),

                Text(
                  'Missing ($missing): '
                  '${_ingredientText(missedIngredients)}',
                  style: textTheme.bodyMedium,
                ),

                const SizedBox(height: 16),

                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _isLoadingDetails
                        ? null
                        : () => _viewRecipe(recipe),
                    icon: const Icon(
                      Icons.restaurant_menu_rounded,
                    ),
                    label: Text(
                      _loadingRecipeId == recipe['id']
                        ? 'Loading...'
                        : 'View Recipe',
                  ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecipeList() {
    if (_isLoading) {
      return const Padding(
        padding: EdgeInsets.all(32),
        child: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_error != null) {
      return Column(
        children: [
          const SizedBox(height: 24),
          Text(_error!),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: _loadRecipes,
            child: const Text('Retry'),
          ),
        ],
      );
    }

    if (_recipes.isEmpty) {
      return const EmptyState(
        icon: Icons.restaurant_rounded,
        title: 'No recipes yet',
        message:
            'Add ingredients to your pantry to receive suggestions.',
      );
    }

    return Column(
      children: [
        for (final recipe in _recipes)
          _buildRecipeCard(recipe),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: offWhite,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PageHeader(
              title: 'Recipe Suggestions',
              trailing: IconButton(
                icon: const Icon(Icons.refresh_rounded),
                tooltip: 'Refresh Recipes',
                onPressed: _isLoading || _isLoadingDetails
                    ? null
                    : _loadRecipes,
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
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Ready to cook!',
                                style:
                                    textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                'Discover recipes based on '
                                'ingredients in your pantry.',
                                style:
                                    textTheme.bodySmall?.copyWith(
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

                  const SectionTitle(
                    'Recommended for You',
                  ),

                  const SizedBox(height: 12),

                  _buildRecipeList(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
