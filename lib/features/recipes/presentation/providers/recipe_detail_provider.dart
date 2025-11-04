import 'package:flutter/foundation.dart';
import 'package:hotreload/features/recipes/domain/entities/recipe.dart';
import 'package:hotreload/features/recipes/domain/usecases/get_recipe_details.dart';

/// Provider for managing a single recipe's detailed state
/// Following the Single Responsibility Principle (SRP)
class RecipeDetailProvider with ChangeNotifier {
  final GetRecipeDetails getRecipeDetailsUseCase;

  RecipeDetailProvider({required this.getRecipeDetailsUseCase});

  // State variables
  Recipe? _recipe;
  bool _isLoading = false;
  String? _error;

  // Getters
  Recipe? get recipe => _recipe;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Load recipe details by ID
  Future<void> loadRecipeDetails(int recipeId) async {
    _isLoading = true;
    _error = null;
    _recipe = null;
    notifyListeners();

    try {
      _recipe = await getRecipeDetailsUseCase.execute(recipeId: recipeId);
      _error = null;
    } catch (e) {
      _error = _handleError(e);
      _recipe = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Retry loading recipe details
  Future<void> retry(int recipeId) async {
    await loadRecipeDetails(recipeId);
  }

  /// Clear current recipe
  void clear() {
    _recipe = null;
    _error = null;
    _isLoading = false;
    notifyListeners();
  }

  /// Handle errors and return user-friendly messages
  String _handleError(dynamic error) {
    if (error.toString().contains('Invalid API key')) {
      return 'Error de autenticación. Verifica tu API key.';
    } else if (error.toString().contains('Rate limit')) {
      return 'Has excedido el límite de solicitudes. Intenta más tarde.';
    } else if (error.toString().contains('not found')) {
      return 'Receta no encontrada.';
    } else if (error.toString().contains('Network')) {
      return 'Error de conexión. Verifica tu internet.';
    } else {
      return 'Error al cargar la receta. Intenta nuevamente.';
    }
  }
}
