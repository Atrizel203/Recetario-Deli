import 'package:hotreload/features/recipes/domain/entities/recipe_list_item.dart';
import 'package:hotreload/features/recipes/domain/repository/recipes_repository.dart';

/// Use case for searching recipes
/// Following the Single Responsibility Principle (SRP)
/// Each use case encapsulates a single business operation
class SearchRecipes {
  final RecipesRepository repository;

  SearchRecipes({required this.repository});

  /// Execute the search recipes use case
  /// [query] - The search term
  /// [from] - Pagination offset
  /// [size] - Number of results to fetch
  Future<List<RecipeListItem>> execute({
    required String query,
    int from = 0,
    int size = 20,
  }) async {
    if (query.trim().isEmpty) {
      throw ArgumentError('Search query cannot be empty');
    }

    return await repository.searchRecipes(
      query: query,
      from: from,
      size: size,
    );
  }
}
