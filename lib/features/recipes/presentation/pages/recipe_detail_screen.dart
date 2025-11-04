import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:hotreload/features/recipes/presentation/providers/favorites_provider.dart';
import 'package:hotreload/features/recipes/presentation/providers/recipe_detail_provider.dart';
import 'package:hotreload/features/recipes/presentation/widgets/error_view.dart';
import 'package:hotreload/features/recipes/presentation/widgets/loading_shimmer.dart';
import 'package:provider/provider.dart';

/// Recipe detail screen
/// Shows complete recipe information with ingredients and instructions
class RecipeDetailScreen extends StatefulWidget {
  final String recipeId;

  const RecipeDetailScreen({
    super.key,
    required this.recipeId,
  });

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider =
          Provider.of<RecipeDetailProvider>(context, listen: false);
      provider.loadRecipeDetails(int.parse(widget.recipeId));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<RecipeDetailProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const RecipeDetailShimmer();
          }

          if (provider.error != null) {
            return SafeArea(
              child: Column(
                children: [
                  _buildAppBar(null),
                  Expanded(
                    child: ErrorView(
                      message: provider.error!,
                      onRetry: () =>
                          provider.retry(int.parse(widget.recipeId)),
                    ),
                  ),
                ],
              ),
            );
          }

          final recipe = provider.recipe;
          if (recipe == null) {
            return const SizedBox.shrink();
          }

          return CustomScrollView(
            slivers: [
              _buildSliverAppBar(recipe),
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(recipe),
                    _buildMetadata(recipe),
                    if (recipe.nutrition != null) _buildNutrition(recipe),
                    if (recipe.sections.isNotEmpty) _buildIngredients(recipe),
                    if (recipe.instructions.isNotEmpty)
                      _buildInstructions(recipe),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildAppBar(dynamic recipe) {
    return Container(
      padding: const EdgeInsets.all(8),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context),
          ),
          const Spacer(),
          if (recipe != null) _buildFavoriteButton(recipe),
        ],
      ),
    );
  }

  Widget _buildSliverAppBar(dynamic recipe) {
    final colorScheme = Theme.of(context).colorScheme;

    return SliverAppBar(
      expandedHeight: 300,
      pinned: true,
      actions: [
        _buildFavoriteButton(recipe),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            if (recipe.thumbnailUrl != null)
              CachedNetworkImage(
                imageUrl: recipe.thumbnailUrl!,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  color: colorScheme.surfaceContainerHighest,
                  child: const Center(child: CircularProgressIndicator()),
                ),
                errorWidget: (context, url, error) => Container(
                  color: colorScheme.surfaceContainerHighest,
                  child: Icon(
                    Icons.restaurant,
                    size: 64,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              )
            else
              Container(
                color: colorScheme.surfaceContainerHighest,
                child: Icon(
                  Icons.restaurant,
                  size: 64,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            // Gradient overlay
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                height: 100,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      colorScheme.surface.withOpacity(0.8),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFavoriteButton(dynamic recipe) {
    return Consumer<FavoritesProvider>(
      builder: (context, favProvider, child) {
        final isFavorite = favProvider.isFavorite(recipe.id);

        return IconButton(
          icon: Icon(
            isFavorite ? Icons.favorite : Icons.favorite_border,
            color: isFavorite ? Colors.red : null,
          ),
          onPressed: () => favProvider.toggleFavorite(recipe),
        );
      },
    );
  }

  Widget _buildHeader(dynamic recipe) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            recipe.name,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ).animate().fadeIn(duration: 300.ms).slideX(begin: -0.1, end: 0),
          const SizedBox(height: 8),
          if (recipe.description.isNotEmpty)
            Text(
              recipe.description,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ).animate().fadeIn(duration: 400.ms, delay: 100.ms),
        ],
      ),
    );
  }

  Widget _buildMetadata(dynamic recipe) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Wrap(
        spacing: 16,
        runSpacing: 12,
        children: [
          if (recipe.totalTimeMinutes > 0)
            _buildMetadataChip(
              Icons.schedule,
              '${recipe.totalTimeMinutes} min',
              colorScheme,
            ),
          if (recipe.numServings != null)
            _buildMetadataChip(
              Icons.people_outline,
              '${recipe.numServings} porciones',
              colorScheme,
            ),
          if (recipe.rating != null)
            _buildMetadataChip(
              Icons.star,
              recipe.rating!.toStringAsFixed(1),
              colorScheme,
            ),
        ],
      ),
    ).animate().fadeIn(duration: 500.ms, delay: 200.ms);
  }

  Widget _buildMetadataChip(IconData icon, String label, ColorScheme colorScheme) {
    return Chip(
      avatar: Icon(icon, size: 18),
      label: Text(label),
      backgroundColor: colorScheme.secondaryContainer,
      labelStyle: TextStyle(color: colorScheme.onSecondaryContainer),
    );
  }

  Widget _buildNutrition(dynamic recipe) {
    final theme = Theme.of(context);
    final nutrition = recipe.nutrition!;

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Información Nutricional',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              if (nutrition.calories != null)
                _buildNutritionItem('Calorías', '${nutrition.calories}'),
              if (nutrition.protein != null)
                _buildNutritionItem('Proteína', '${nutrition.protein}g'),
              if (nutrition.carbohydrates != null)
                _buildNutritionItem('Carbohidratos', '${nutrition.carbohydrates}g'),
              if (nutrition.fat != null)
                _buildNutritionItem('Grasa', '${nutrition.fat}g'),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(duration: 600.ms, delay: 300.ms);
  }

  Widget _buildNutritionItem(String label, String value) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: colorScheme.tertiaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: colorScheme.onTertiaryContainer,
            ),
          ),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onTertiaryContainer,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIngredients(dynamic recipe) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Ingredientes',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          ...recipe.sections.map((section) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (section.name != null) ...[
                  Text(
                    section.name!,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                ...section.components.map((ingredient) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.circle,
                          size: 8,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            ingredient.rawText,
                            style: theme.textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
                const SizedBox(height: 16),
              ],
            );
          }),
        ],
      ),
    ).animate().fadeIn(duration: 700.ms, delay: 400.ms);
  }

  Widget _buildInstructions(dynamic recipe) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Instrucciones',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          ...recipe.instructions.asMap().entries.map((entry) {
            final index = entry.key;
            final instruction = entry.value;

            return Padding(
              padding: const EdgeInsets.only(bottom: 16.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primaryContainer,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        '${index + 1}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.onPrimaryContainer,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      instruction.displayText,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    ).animate().fadeIn(duration: 800.ms, delay: 500.ms);
  }
}
