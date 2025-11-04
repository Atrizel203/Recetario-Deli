import 'package:flutter/foundation.dart';
import 'package:hotreload/features/recipes/domain/entities/recipe_list_item.dart';
import 'package:hotreload/features/recipes/domain/usecases/get_recipes_by_tag.dart';
import 'package:hotreload/features/recipes/domain/usecases/get_recipes_list.dart';
import 'package:hotreload/features/recipes/domain/usecases/search_recipes.dart';

/// Provider for managing recipes state
/// Following the Single Responsibility Principle (SRP)
/// This provider handles recipe lists and search functionality
class RecipesProvider with ChangeNotifier {
  final SearchRecipes searchRecipesUseCase;
  final GetRecipesList getRecipesListUseCase;
  final GetRecipesByTag getRecipesByTagUseCase;

  RecipesProvider({
    required this.searchRecipesUseCase,
    required this.getRecipesListUseCase,
    required this.getRecipesByTagUseCase,
  });

  // State variables
  List<RecipeListItem> _recipes = [];
  List<RecipeListItem> _searchResults = [];
  bool _isLoading = false;
  String? _error;
  String _currentQuery = '';
  String? _currentTag;
  bool _hasMore = true;
  int _currentPage = 0;
  static const int _pageSize = 20;

  // Getters
  List<RecipeListItem> get recipes => _recipes;
  List<RecipeListItem> get searchResults => _searchResults;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get currentQuery => _currentQuery;
  String? get currentTag => _currentTag;
  bool get hasMore => _hasMore;
  bool get isSearching => _currentQuery.isNotEmpty;

  /// Load featured/trending recipes
  Future<void> loadFeaturedRecipes({bool refresh = false}) async {
    if (refresh) {
      _currentPage = 0;
      _hasMore = true;
      _recipes = [];
    }

    if (_isLoading || !_hasMore) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final newRecipes = await getRecipesListUseCase.execute(
        listName: 'featured',
        from: _currentPage * _pageSize,
        size: _pageSize,
      );

      if (newRecipes.length < _pageSize) {
        _hasMore = false;
      }

      _recipes = [..._recipes, ...newRecipes];
      _currentPage++;
      _error = null;
    } catch (e) {
      _error = _handleError(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Search recipes by query
  Future<void> searchRecipes(String query, {bool loadMore = false}) async {
    if (query.trim().isEmpty) {
      clearSearch();
      return;
    }

    if (!loadMore) {
      _currentPage = 0;
      _hasMore = true;
      _searchResults = [];
      _currentQuery = query;
    }

    if (_isLoading || !_hasMore) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final results = await searchRecipesUseCase.execute(
        query: query,
        from: _currentPage * _pageSize,
        size: _pageSize,
      );

      if (results.length < _pageSize) {
        _hasMore = false;
      }

      _searchResults = [..._searchResults, ...results];
      _currentPage++;
      _error = null;
    } catch (e) {
      _error = _handleError(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Filter recipes by tag
  Future<void> filterByTag(String tag, {bool loadMore = false}) async {
    if (!loadMore) {
      _currentPage = 0;
      _hasMore = true;
      _searchResults = [];
      _currentTag = tag;
      _currentQuery = '';
    }

    if (_isLoading || !_hasMore) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final results = await getRecipesByTagUseCase.execute(
        tag: tag,
        from: _currentPage * _pageSize,
        size: _pageSize,
      );

      if (results.length < _pageSize) {
        _hasMore = false;
      }

      _searchResults = [..._searchResults, ...results];
      _currentPage++;
      _error = null;
    } catch (e) {
      _error = _handleError(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Clear search and return to featured recipes
  void clearSearch() {
    _searchResults = [];
    _currentQuery = '';
    _currentTag = null;
    _currentPage = 0;
    _hasMore = true;
    _error = null;
    notifyListeners();
  }

  /// Retry last failed operation
  Future<void> retry() async {
    if (_currentQuery.isNotEmpty) {
      await searchRecipes(_currentQuery);
    } else if (_currentTag != null) {
      await filterByTag(_currentTag!);
    } else {
      await loadFeaturedRecipes(refresh: true);
    }
  }

  /// Handle errors and return user-friendly messages
  String _handleError(dynamic error) {
    if (error.toString().contains('Invalid API key')) {
      return 'Error de autenticación. Verifica tu API key.';
    } else if (error.toString().contains('Rate limit')) {
      return 'Has excedido el límite de solicitudes. Intenta más tarde.';
    } else if (error.toString().contains('Network')) {
      return 'Error de conexión. Verifica tu internet.';
    } else {
      return 'Error al cargar recetas. Intenta nuevamente.';
    }
  }
}
