import 'package:hotreload/features/recipes/data/datasources/recipes_local_datasource.dart';
import 'package:hotreload/features/recipes/data/datasources/recipes_remote_datasource.dart';
import 'package:hotreload/features/recipes/domain/entities/recipe.dart';
import 'package:hotreload/features/recipes/domain/entities/recipe_list_item.dart';
import 'package:hotreload/features/recipes/domain/repository/recipes_repository.dart';

/// Implementation of RecipesRepository
/// This class bridges the domain and data layers
/// Following the Repository Pattern and Dependency Inversion Principle (DIP)
class RecipesRepositoryImpl implements RecipesRepository {
  final RecipesRemoteDataSource remoteDataSource;
  final RecipesLocalDataSource localDataSource;

  RecipesRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<List<RecipeListItem>> searchRecipes({
    required String query,
    int from = 0,
    int size = 20,
  }) async {
    // Fetch from remote source
    final recipes = await remoteDataSource.searchRecipes(
      query: query,
      from: from,
      size: size,
    );

    return recipes;
  }

  @override
  Future<List<RecipeListItem>> getRecipesByTag({
    required String tag,
    int from = 0,
    int size = 20,
  }) async {
    // Fetch from remote source
    final recipes = await remoteDataSource.getRecipesByTag(
      tag: tag,
      from: from,
      size: size,
    );

    return recipes;
  }

  @override
  Future<Recipe> getRecipeDetails({required int recipeId}) async {
    // Try to get from cache first
    final cachedRecipe = await localDataSource.getCachedRecipe(recipeId);

    if (cachedRecipe != null) {
      return cachedRecipe;
    }

    // If not in cache, fetch from remote
    final recipe = await remoteDataSource.getRecipeDetails(recipeId: recipeId);

    // Cache the recipe for future use
    try {
      await localDataSource.cacheRecipe(recipe);
    } catch (e) {
      // Continue even if caching fails
    }

    return recipe;
  }

  @override
  Future<List<RecipeListItem>> getRecipesList({
    required String listName,
    int from = 0,
    int size = 20,
  }) async {
    // Fetch from remote source
    final recipes = await remoteDataSource.getRecipesList(
      listName: listName,
      from: from,
      size: size,
    );

    return recipes;
  }

  @override
  Future<List<String>> getAutocompleteSuggestions({required String prefix}) async {
    return await remoteDataSource.getAutocompleteSuggestions(prefix: prefix);
  }

  @override
  Future<List<String>> getTags() async {
    return await remoteDataSource.getTags();
  }
}
