import 'package:flutter/foundation.dart';
import 'package:hotreload/features/recipes/data/datasources/recipes_local_datasource.dart';
import 'package:hotreload/features/recipes/data/models/recipe_model.dart';
import 'package:hotreload/features/recipes/domain/entities/recipe.dart';

/// Provider for managing favorite recipes
/// Following the Single Responsibility Principle (SRP)
class FavoritesProvider with ChangeNotifier {
  final RecipesLocalDataSource localDataSource;

  FavoritesProvider({required this.localDataSource}) {
    _loadFavorites();
  }

  // State variables
  List<Recipe> _favorites = [];
  Set<int> _favoriteIds = {};
  bool _isLoading = false;
  String? _error;

  // Getters
  List<Recipe> get favorites => _favorites;
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get favoritesCount => _favorites.length;

  /// Check if a recipe is favorite
  bool isFavorite(int recipeId) {
    return _favoriteIds.contains(recipeId);
  }

  /// Load favorites from local storage
  Future<void> _loadFavorites() async {
    _isLoading = true;
    notifyListeners();

    try {
      _favorites = await localDataSource.getFavorites();
      _favoriteIds = _favorites.map((r) => r.id).toSet();
      _error = null;
    } catch (e) {
      _error = 'Error al cargar favoritos: ${e.toString()}';
      _favorites = [];
      _favoriteIds = {};
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Add a recipe to favorites
  Future<void> addFavorite(Recipe recipe) async {
    try {
      // Convert to RecipeModel if needed
      final recipeModel = recipe is RecipeModel
          ? recipe
          : RecipeModel(
              id: recipe.id,
              name: recipe.name,
              description: recipe.description,
              thumbnailUrl: recipe.thumbnailUrl,
              videoUrl: recipe.videoUrl,
              cookTimeMinutes: recipe.cookTimeMinutes,
              prepTimeMinutes: recipe.prepTimeMinutes,
              servings: recipe.servings,
              instructions: recipe.instructions,
              sections: recipe.sections,
              tags: recipe.tags,
              nutrition: recipe.nutrition,
              rating: recipe.rating,
              numServings: recipe.numServings,
            );

      await localDataSource.cacheFavorite(recipeModel);

      // Update local state
      _favorites = [..._favorites, recipe];
      _favoriteIds.add(recipe.id);
      _error = null;

      notifyListeners();
    } catch (e) {
      _error = 'Error al guardar favorito: ${e.toString()}';
      notifyListeners();
    }
  }

  /// Remove a recipe from favorites
  Future<void> removeFavorite(int recipeId) async {
    try {
      await localDataSource.removeFavorite(recipeId);

      // Update local state
      _favorites = _favorites.where((r) => r.id != recipeId).toList();
      _favoriteIds.remove(recipeId);
      _error = null;

      notifyListeners();
    } catch (e) {
      _error = 'Error al eliminar favorito: ${e.toString()}';
      notifyListeners();
    }
  }

  /// Toggle favorite status
  Future<void> toggleFavorite(Recipe recipe) async {
    if (isFavorite(recipe.id)) {
      await removeFavorite(recipe.id);
    } else {
      await addFavorite(recipe);
    }
  }

  /// Clear all favorites
  Future<void> clearAllFavorites() async {
    try {
      final favoriteIds = List<int>.from(_favoriteIds);

      for (final id in favoriteIds) {
        await localDataSource.removeFavorite(id);
      }

      _favorites = [];
      _favoriteIds = {};
      _error = null;

      notifyListeners();
    } catch (e) {
      _error = 'Error al limpiar favoritos: ${e.toString()}';
      notifyListeners();
    }
  }

  /// Refresh favorites from storage
  Future<void> refresh() async {
    await _loadFavorites();
  }
}
