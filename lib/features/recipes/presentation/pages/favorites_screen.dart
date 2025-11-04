import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:hotreload/core/router/routes.dart';
import 'package:hotreload/features/recipes/domain/entities/recipe_list_item.dart';
import 'package:hotreload/features/recipes/presentation/providers/favorites_provider.dart';
import 'package:hotreload/features/recipes/presentation/widgets/error_view.dart';
import 'package:hotreload/features/recipes/presentation/widgets/recipe_card.dart';
import 'package:provider/provider.dart';

/// Favorites screen showing saved recipes
/// Demonstrates local storage integration
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: _buildBody(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => context.pop(),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Favoritos',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ).animate().fadeIn(duration: 300.ms).slideX(begin: -0.1, end: 0),
              ),
              Consumer<FavoritesProvider>(
                builder: (context, provider, child) {
                  if (provider.favorites.isEmpty) return const SizedBox.shrink();

                  return IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => _showClearConfirmation(context),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 8),
          Consumer<FavoritesProvider>(
            builder: (context, provider, child) {
              return Text(
                '${provider.favoritesCount} recetas guardadas',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ).animate().fadeIn(duration: 400.ms, delay: 100.ms);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    return Consumer<FavoritesProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (provider.error != null) {
          return ErrorView(
            message: provider.error!,
            onRetry: provider.refresh,
          );
        }

        if (provider.favorites.isEmpty) {
          return EmptyView(
            message: 'No tienes recetas favoritas.\nExplora y guarda tus recetas preferidas.',
            icon: Icons.favorite_border,
            action: FilledButton.icon(
              onPressed: () => context.push(AppRoutes.recipesPath),
              icon: const Icon(Icons.explore),
              label: const Text('Explorar Recetas'),
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: provider.refresh,
          child: GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: _getCrossAxisCount(context),
              childAspectRatio: 0.75,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: provider.favorites.length,
            itemBuilder: (context, index) {
              final recipe = provider.favorites[index];

              // Convert Recipe to RecipeListItem for the card
              final recipeListItem = RecipeListItem(
                id: recipe.id,
                name: recipe.name,
                description: recipe.description,
                thumbnailUrl: recipe.thumbnailUrl,
                totalTimeMinutes: recipe.totalTimeMinutes,
                tags: recipe.tags,
                rating: recipe.rating,
                numServings: recipe.numServings,
              );

              return RecipeCard(
                recipe: recipeListItem,
                onTap: () => _navigateToDetail(context, recipe.id),
              ).animate().fadeIn(
                duration: 300.ms,
                delay: (50 * index).ms,
              );
            },
          ),
        );
      },
    );
  }

  int _getCrossAxisCount(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width > 1200) return 4;
    if (width > 800) return 3;
    return 2;
  }

  void _navigateToDetail(BuildContext context, int recipeId) {
    context.push('${AppRoutes.recipesPath}/$recipeId');
  }

  void _showClearConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar todos los favoritos'),
        content: const Text(
          '¿Estás seguro de que deseas eliminar todas las recetas favoritas?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              Provider.of<FavoritesProvider>(context, listen: false)
                  .clearAllFavorites();
            },
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }
}
