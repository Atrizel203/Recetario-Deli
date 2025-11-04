import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:hotreload/features/recipes/domain/entities/recipe_list_item.dart';
import 'package:hotreload/features/recipes/domain/entities/recipe.dart';
import 'package:provider/provider.dart';
import 'package:hotreload/features/recipes/presentation/providers/favorites_provider.dart';

/// Reusable recipe card widget
/// Following Material You design principles
/// Demonstrates widget reusability and composition
class RecipeCard extends StatelessWidget {
  final RecipeListItem recipe;
  final VoidCallback onTap;

  const RecipeCard({
    super.key,
    required this.recipe,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: colorScheme.outlineVariant.withOpacity(0.5),
          width: 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Recipe image with favorite button
            _buildImage(context),

            // Recipe info
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Recipe name
                  Text(
                    recipe.name,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),

                  if (recipe.description != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      recipe.description!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],

                  const SizedBox(height: 8),

                  // Recipe metadata
                  _buildMetadata(context),
                ],
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.1, end: 0);
  }

  Widget _buildImage(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Stack(
      children: [
        AspectRatio(
          aspectRatio: 16 / 9,
          child: recipe.thumbnailUrl != null
              ? CachedNetworkImage(
                  imageUrl: recipe.thumbnailUrl!,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    color: colorScheme.surfaceContainerHighest,
                    child: Center(
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: colorScheme.primary,
                      ),
                    ),
                  ),
                  errorWidget: (context, url, error) => Container(
                    color: colorScheme.surfaceContainerHighest,
                    child: Icon(
                      Icons.restaurant,
                      size: 48,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                )
              : Container(
                  color: colorScheme.surfaceContainerHighest,
                  child: Icon(
                    Icons.restaurant,
                    size: 48,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
        ),

        // Favorite button
        Positioned(
          top: 8,
          right: 8,
          child: _buildFavoriteButton(context),
        ),

        // Rating badge (if available)
        if (recipe.rating != null)
          Positioned(
            bottom: 8,
            left: 8,
            child: _buildRatingBadge(context),
          ),
      ],
    );
  }

  Widget _buildFavoriteButton(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final favoritesProvider = Provider.of<FavoritesProvider>(context);
    final isFavorite = favoritesProvider.isFavorite(recipe.id);

    return Material(
      color: colorScheme.surface.withOpacity(0.9),
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          // Convert RecipeListItem to Recipe for favorites
          final recipeForFavorite = Recipe(
            id: recipe.id,
            name: recipe.name,
            description: recipe.description ?? '',
            thumbnailUrl: recipe.thumbnailUrl,
            videoUrl: null,
            cookTimeMinutes: recipe.totalTimeMinutes,
            prepTimeMinutes: 0,
            servings: recipe.numServings,
            instructions: const [],
            sections: const [],
            tags: recipe.tags,
            nutrition: null,
            rating: recipe.rating,
            numServings: recipe.numServings,
          );

          favoritesProvider.toggleFavorite(recipeForFavorite);
        },
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Icon(
            isFavorite ? Icons.favorite : Icons.favorite_border,
            color: isFavorite ? Colors.red : colorScheme.onSurface,
            size: 20,
          ),
        ),
      ),
    );
  }

  Widget _buildRatingBadge(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer.withOpacity(0.9),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.star,
            size: 14,
            color: colorScheme.onPrimaryContainer,
          ),
          const SizedBox(width: 4),
          Text(
            recipe.rating!.toStringAsFixed(1),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: colorScheme.onPrimaryContainer,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetadata(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Wrap(
      spacing: 12,
      runSpacing: 4,
      children: [
        if (recipe.totalTimeMinutes != null)
          _buildMetadataItem(
            context,
            Icons.schedule,
            '${recipe.totalTimeMinutes} min',
          ),
        if (recipe.numServings != null)
          _buildMetadataItem(
            context,
            Icons.people_outline,
            '${recipe.numServings} porciones',
          ),
      ],
    );
  }

  Widget _buildMetadataItem(
    BuildContext context,
    IconData icon,
    String text,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 16,
          color: colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: 4),
        Text(
          text,
          style: theme.textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
