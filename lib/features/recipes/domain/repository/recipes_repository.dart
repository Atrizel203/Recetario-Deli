import 'package:hotreload/features/recipes/domain/entities/recipe.dart';
import 'package:hotreload/features/recipes/domain/entities/recipe_list_item.dart';

/// Repository interface following the Repository Pattern
/// This abstraction allows us to follow the Dependency Inversion Principle (DIP)
/// The domain layer defines the contract, but doesn't depend on implementation details
abstract class RecipesRepository {
  /// Fetches a list of recipes based on search query
  /// Returns a list of [RecipeListItem] or throws an exception
  Future<List<RecipeListItem>> searchRecipes({
    required String query,
    int from = 0,
    int size = 20,
  });

  /// Fetches recipes by tag/category
  Future<List<RecipeListItem>> getRecipesByTag({
    required String tag,
    int from = 0,
    int size = 20,
  });

  /// Fetches detailed information about a specific recipe
  /// Returns a [Recipe] entity or throws an exception
  Future<Recipe> getRecipeDetails({required int recipeId});

  /// Fetches a list of recipes from a specific list (e.g., "trending", "popular")
  Future<List<RecipeListItem>> getRecipesList({
    required String listName,
    int from = 0,
    int size = 20,
  });

  /// Fetches autocomplete suggestions for search
  Future<List<String>> getAutocompleteSuggestions({required String prefix});

  /// Fetches available tags/categories
  Future<List<String>> getTags();
}
