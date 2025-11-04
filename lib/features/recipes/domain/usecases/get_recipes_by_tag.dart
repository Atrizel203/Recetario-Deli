import 'package:hotreload/features/recipes/domain/entities/recipe_list_item.dart';
import 'package:hotreload/features/recipes/domain/repository/recipes_repository.dart';

/// Use case for fetching recipes by tag/category
/// Following the Single Responsibility Principle (SRP)
class GetRecipesByTag {
  final RecipesRepository repository;

  GetRecipesByTag({required this.repository});

  /// Execute the get recipes by tag use case
  /// [tag] - The tag/category to filter by
  /// [from] - Pagination offset
  /// [size] - Number of results to fetch
  Future<List<RecipeListItem>> execute({
    required String tag,
    int from = 0,
    int size = 20,
  }) async {
    if (tag.trim().isEmpty) {
      throw ArgumentError('Tag cannot be empty');
    }

    return await repository.getRecipesByTag(
      tag: tag,
      from: from,
      size: size,
    );
  }
}
