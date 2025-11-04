import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:hotreload/core/router/routes.dart';
import 'package:hotreload/features/recipes/presentation/providers/recipes_provider.dart';
import 'package:hotreload/features/recipes/presentation/widgets/error_view.dart';
import 'package:hotreload/features/recipes/presentation/widgets/loading_shimmer.dart';
import 'package:hotreload/features/recipes/presentation/widgets/recipe_card.dart';
import 'package:hotreload/features/recipes/presentation/widgets/search_bar_widget.dart';
import 'package:provider/provider.dart';

/// Main recipes screen with search and browse functionality
/// Following Material You design principles and responsive design
class RecipesScreen extends StatefulWidget {
  const RecipesScreen({super.key});

  @override
  State<RecipesScreen> createState() => _RecipesScreenState();
}

class _RecipesScreenState extends State<RecipesScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<RecipesProvider>(context, listen: false);
      if (provider.recipes.isEmpty && !provider.isLoading) {
        provider.loadFeaturedRecipes();
      }
    });

    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent * 0.8) {
      final provider = Provider.of<RecipesProvider>(context, listen: false);

      if (provider.isSearching && provider.currentQuery.isNotEmpty) {
        provider.searchRecipes(provider.currentQuery, loadMore: true);
      } else if (provider.currentTag != null) {
        provider.filterByTag(provider.currentTag!, loadMore: true);
      } else {
        provider.loadFeaturedRecipes();
      }
    }
  }

  void _onSearch(String query) {
    final provider = Provider.of<RecipesProvider>(context, listen: false);
    if (query.trim().isEmpty) {
      provider.clearSearch();
    } else {
      provider.searchRecipes(query);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: _buildBody(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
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
                onPressed: () => Navigator.pop(context),
                tooltip: 'Volver',
              ),
              Expanded(
                child: Text(
                  'Recetas',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ).animate().fadeIn(duration: 300.ms).slideX(begin: -0.1, end: 0),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SearchBarWidget(
            controller: _searchController,
            onSearch: _onSearch,
            onFilterTap: _showFilterBottomSheet,
          ).animate().fadeIn(duration: 400.ms, delay: 100.ms),
        ],
      ),
    );
  }

  Widget _buildBody() {
    return Consumer<RecipesProvider>(
      builder: (context, provider, child) {
        final recipes = provider.isSearching
            ? provider.searchResults
            : provider.recipes;

        if (provider.isLoading && recipes.isEmpty) {
          return const LoadingShimmer();
        }

        if (provider.error != null && recipes.isEmpty) {
          return ErrorView(
            message: provider.error!,
            onRetry: provider.retry,
          );
        }

        if (recipes.isEmpty) {
          return EmptyView(
            message: provider.isSearching
                ? 'No se encontraron recetas.\nIntenta con otra búsqueda.'
                : 'No hay recetas disponibles.',
            icon: provider.isSearching
                ? Icons.search_off
                : Icons.restaurant_menu,
          );
        }

        return RefreshIndicator(
          onRefresh: () async {
            if (provider.isSearching && provider.currentQuery.isNotEmpty) {
              await provider.searchRecipes(provider.currentQuery);
            } else {
              await provider.loadFeaturedRecipes(refresh: true);
            }
          },
          child: GridView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.all(16),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: _getCrossAxisCount(context),
              childAspectRatio: 0.75,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: recipes.length + (provider.hasMore ? 1 : 0),
            itemBuilder: (context, index) {
              if (index >= recipes.length) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(16.0),
                    child: CircularProgressIndicator(),
                  ),
                );
              }

              final recipe = recipes[index];
              return RecipeCard(
                recipe: recipe,
                onTap: () => _navigateToDetail(recipe.id),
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

  void _navigateToDetail(int recipeId) {
    context.push('${AppRoutes.recipesPath}/$recipeId');
  }

  void _showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      builder: (context) => _FilterBottomSheet(
        onFilterSelected: (tag) {
          Navigator.pop(context);
          final provider =
              Provider.of<RecipesProvider>(context, listen: false);
          provider.filterByTag(tag);
        },
      ),
    );
  }
}

/// Filter bottom sheet widget
class _FilterBottomSheet extends StatelessWidget {
  final Function(String) onFilterSelected;

  const _FilterBottomSheet({required this.onFilterSelected});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final categories = [
      {'name': 'Desayuno', 'icon': Icons.free_breakfast, 'tag': 'breakfast'},
      {'name': 'Almuerzo', 'icon': Icons.lunch_dining, 'tag': 'lunch'},
      {'name': 'Cena', 'icon': Icons.dinner_dining, 'tag': 'dinner'},
      {'name': 'Postre', 'icon': Icons.cake, 'tag': 'desserts'},
      {'name': 'Vegetariano', 'icon': Icons.eco, 'tag': 'vegetarian'},
      {'name': 'Saludable', 'icon': Icons.favorite, 'tag': 'healthy'},
    ];

    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Filtrar por categoría',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 24),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              childAspectRatio: 1,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final category = categories[index];
              return Material(
                color: colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  onTap: () => onFilterSelected(category['tag'] as String),
                  borderRadius: BorderRadius.circular(16),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        category['icon'] as IconData,
                        size: 32,
                        color: colorScheme.primary,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        category['name'] as String,
                        style: theme.textTheme.bodySmall,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
