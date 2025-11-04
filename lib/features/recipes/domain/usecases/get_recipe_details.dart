import 'package:hotreload/features/recipes/domain/entities/recipe.dart';
import 'package:hotreload/features/recipes/domain/repository/recipes_repository.dart';

/// Use case for fetching recipe details
/// Following the Single Responsibility Principle (SRP)
class GetRecipeDetails {
  final RecipesRepository repository;

  GetRecipeDetails({required this.repository});

  /// Execute the get recipe details use case
  /// [recipeId] - The ID of the recipe to fetch
  Future<Recipe> execute({required int recipeId}) async {
    if (recipeId <= 0) {
      throw ArgumentError('Recipe ID must be positive');
    }

    return await repository.getRecipeDetails(recipeId: recipeId);
  }
}
