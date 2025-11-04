import 'dart:convert';
import 'package:hotreload/core/error/exception.dart';
import 'package:hotreload/features/recipes/data/models/recipe_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Local data source for recipes (favorites and cache)
/// Follows the Interface Segregation Principle (ISP)
abstract class RecipesLocalDataSource {
  Future<void> cacheFavorite(RecipeModel recipe);
  Future<void> removeFavorite(int recipeId);
  Future<List<RecipeModel>> getFavorites();
  Future<bool> isFavorite(int recipeId);
  Future<void> cacheRecipe(RecipeModel recipe);
  Future<RecipeModel?> getCachedRecipe(int recipeId);
}

/// Implementation of RecipesLocalDataSource using SharedPreferences
class RecipesLocalDataSourceImpl implements RecipesLocalDataSource {
  final SharedPreferences sharedPreferences;
  static const String favoritesKey = 'CACHED_FAVORITES';
  static const String recipesCacheKeyPrefix = 'CACHED_RECIPE_';

  RecipesLocalDataSourceImpl({required this.sharedPreferences});

  @override
  Future<void> cacheFavorite(RecipeModel recipe) async {
    try {
      final favorites = await getFavorites();

      // Check if already exists
      final existingIndex = favorites.indexWhere((r) => r.id == recipe.id);

      if (existingIndex == -1) {
        favorites.add(recipe);
      } else {
        favorites[existingIndex] = recipe;
      }

      final jsonList = favorites.map((r) => r.toJson()).toList();
      final jsonString = json.encode(jsonList);

      await sharedPreferences.setString(favoritesKey, jsonString);
    } catch (e) {
      throw CacheException('Failed to cache favorite: ${e.toString()}');
    }
  }

  @override
  Future<void> removeFavorite(int recipeId) async {
    try {
      final favorites = await getFavorites();
      favorites.removeWhere((r) => r.id == recipeId);

      final jsonList = favorites.map((r) => r.toJson()).toList();
      final jsonString = json.encode(jsonList);

      await sharedPreferences.setString(favoritesKey, jsonString);
    } catch (e) {
      throw CacheException('Failed to remove favorite: ${e.toString()}');
    }
  }

  @override
  Future<List<RecipeModel>> getFavorites() async {
    try {
      final jsonString = sharedPreferences.getString(favoritesKey);

      if (jsonString == null || jsonString.isEmpty) {
        return [];
      }

      final jsonList = json.decode(jsonString) as List<dynamic>;
      return jsonList.map((json) => RecipeModel.fromJson(json)).toList();
    } catch (e) {
      throw CacheException('Failed to get favorites: ${e.toString()}');
    }
  }

  @override
  Future<bool> isFavorite(int recipeId) async {
    try {
      final favorites = await getFavorites();
      return favorites.any((r) => r.id == recipeId);
    } catch (e) {
      return false;
    }
  }

  @override
  Future<void> cacheRecipe(RecipeModel recipe) async {
    try {
      final jsonString = json.encode(recipe.toJson());
      await sharedPreferences.setString(
        '$recipesCacheKeyPrefix${recipe.id}',
        jsonString,
      );
    } catch (e) {
      throw CacheException('Failed to cache recipe: ${e.toString()}');
    }
  }

  @override
  Future<RecipeModel?> getCachedRecipe(int recipeId) async {
    try {
      final jsonString = sharedPreferences.getString('$recipesCacheKeyPrefix$recipeId');

      if (jsonString == null || jsonString.isEmpty) {
        return null;
      }

      final jsonMap = json.decode(jsonString) as Map<String, dynamic>;
      return RecipeModel.fromJson(jsonMap);
    } catch (e) {
      return null;
    }
  }
}
