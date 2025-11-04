import 'package:hotreload/features/recipes/domain/entities/recipe_list_item.dart';
import 'package:hotreload/features/recipes/domain/repository/recipes_repository.dart';

/// Use case for fetching curated recipe lists (trending, popular, etc.)
/// Following the Single Responsibility Principle (SRP)
class GetRecipesList {
  final RecipesRepository repository;

  GetRecipesList({required this.repository});

  /// Execute the get recipes list use case
  /// [listName] - Name of the list to fetch (e.g., "trending", "popular")
  /// [from] - Pagination offset
  /// [size] - Number of results to fetch
  Future<List<RecipeListItem>> execute({
    required String listName,
    int from = 0,
    int size = 20,
  }) async {
    if (listName.trim().isEmpty) {
      throw ArgumentError('List name cannot be empty');
    }

    return await repository.getRecipesList(
      listName: listName,
      from: from,
      size: size,
    );
  }
}
