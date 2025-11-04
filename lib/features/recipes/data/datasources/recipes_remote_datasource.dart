import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:hotreload/core/error/exception.dart';
import 'package:hotreload/core/network/http_client.dart';
import 'package:hotreload/features/recipes/data/models/recipe_list_item_model.dart';
import 'package:hotreload/features/recipes/data/models/recipe_model.dart';

/// Remote data source for recipes using RapidAPI
/// Follows the Interface Segregation Principle (ISP)
abstract class RecipesRemoteDataSource {
  Future<List<RecipeListItemModel>> searchRecipes({
    required String query,
    int from = 0,
    int size = 20,
  });

  Future<List<RecipeListItemModel>> getRecipesByTag({
    required String tag,
    int from = 0,
    int size = 20,
  });

  Future<RecipeModel> getRecipeDetails({required int recipeId});

  Future<List<RecipeListItemModel>> getRecipesList({
    required String listName,
    int from = 0,
    int size = 20,
  });

  Future<List<String>> getAutocompleteSuggestions({required String prefix});

  Future<List<String>> getTags();
}

/// Implementation of RecipesRemoteDataSource using Tasty API from RapidAPI
class RecipesRemoteDataSourceImpl implements RecipesRemoteDataSource {
  final HttpClient httpClient;
  late final String apiKey;
  late final String apiHost;
  late final String baseUrl;

  RecipesRemoteDataSourceImpl({required this.httpClient}) {
    // Load API configuration from environment variables
    apiKey = dotenv.env['RAPIDAPI_KEY'] ?? '';
    apiHost = dotenv.env['RAPIDAPI_HOST'] ?? 'tasty.p.rapidapi.com';
    baseUrl = dotenv.env['RAPIDAPI_BASE_URL'] ?? 'https://tasty.p.rapidapi.com';

    // Warning: API key not configured, but allow app to run for development
    if (apiKey.isEmpty || apiKey == 'your_rapidapi_key_here') {
      print('WARNING: RAPIDAPI_KEY not configured. Recipe features will not work.');
      print('Please set a valid API key in your .env file to use recipe features.');
      apiKey = 'not_configured'; // Set a placeholder to prevent crashes
    }
  }

  /// Common headers for all API requests
  Map<String, String> get _headers => {
        'X-RapidAPI-Key': apiKey,
        'X-RapidAPI-Host': apiHost,
        'Content-Type': 'application/json',
      };

  @override
  Future<List<RecipeListItemModel>> searchRecipes({
    required String query,
    int from = 0,
    int size = 20,
  }) async {
    try {
      // gustar.io uses /search_api endpoint with text parameter
      final uri = Uri.parse('$baseUrl/search_api').replace(queryParameters: {
        'text': query,
        // Optional: can add diet, difficulty, timeLimit filters
      });

      final response = await httpClient.client.get(uri, headers: _headers);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        // gustar.io returns an array of recipes directly
        if (data is List) {
          // Take only the requested size
          final limitedResults = data.take(size).toList();
          return limitedResults
              .map((json) => RecipeListItemModel.fromJson(json))
              .toList();
        }

        return [];
      } else if (response.statusCode == 401) {
        throw UnauthorizedException('Invalid API key');
      } else if (response.statusCode == 429) {
        throw ServerException('Rate limit exceeded. Please try again later.');
      } else {
        throw ServerException(
            'Failed to search recipes: ${response.statusCode}');
      }
    } catch (e) {
      if (e is ServerException || e is UnauthorizedException) {
        rethrow;
      }
      throw ServerException('Network error: ${e.toString()}');
    }
  }

  @override
  Future<List<RecipeListItemModel>> getRecipesByTag({
    required String tag,
    int from = 0,
    int size = 20,
  }) async {
    try {
      // gustar.io uses diet parameter for filtering
      final uri = Uri.parse('$baseUrl/search_api').replace(queryParameters: {
        'diet': tag, // Use tag as diet filter
      });

      final response = await httpClient.client.get(uri, headers: _headers);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data is List) {
          final limitedResults = data.take(size).toList();
          return limitedResults
              .map((json) => RecipeListItemModel.fromJson(json))
              .toList();
        }

        return [];
      } else if (response.statusCode == 401) {
        throw UnauthorizedException('Invalid API key');
      } else if (response.statusCode == 429) {
        throw ServerException('Rate limit exceeded. Please try again later.');
      } else {
        throw ServerException(
            'Failed to get recipes by tag: ${response.statusCode}');
      }
    } catch (e) {
      if (e is ServerException || e is UnauthorizedException) {
        rethrow;
      }
      throw ServerException('Network error: ${e.toString()}');
    }
  }

  @override
  Future<RecipeModel> getRecipeDetails({required int recipeId}) async {
    try {
      final uri = Uri.parse('$baseUrl/recipes/get-more-info')
          .replace(queryParameters: {
        'id': recipeId.toString(),
      });

      final response = await httpClient.client.get(uri, headers: _headers);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return RecipeModel.fromJson(data);
      } else if (response.statusCode == 401) {
        throw UnauthorizedException('Invalid API key');
      } else if (response.statusCode == 404) {
        throw NotFoundException('Recipe not found');
      } else if (response.statusCode == 429) {
        throw ServerException('Rate limit exceeded. Please try again later.');
      } else {
        throw ServerException(
            'Failed to get recipe details: ${response.statusCode}');
      }
    } catch (e) {
      if (e is ServerException ||
          e is UnauthorizedException ||
          e is NotFoundException) {
        rethrow;
      }
      throw ServerException('Network error: ${e.toString()}');
    }
  }

  @override
  Future<List<RecipeListItemModel>> getRecipesList({
    required String listName,
    int from = 0,
    int size = 20,
  }) async {
    try {
      // gustar.io doesn't have a feeds endpoint, so we'll use search with a default search term
      // to get a general list of German recipes
      final uri = Uri.parse('$baseUrl/search_api').replace(queryParameters: {
        'text': 'kuchen', // German for "cake" - a popular search term
      });

      print('Fetching recipes from: $uri');
      print('Headers: $_headers');

      final response = await httpClient.client.get(uri, headers: _headers);

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data is List) {
          print('Recipes count: ${data.length}');
          final limitedResults = data.skip(from).take(size).toList();
          return limitedResults
              .map((json) => RecipeListItemModel.fromJson(json))
              .toList();
        }

        print('Data is not a list: $data');
        return [];
      } else if (response.statusCode == 401) {
        throw UnauthorizedException('Invalid API key');
      } else if (response.statusCode == 429) {
        throw ServerException('Rate limit exceeded. Please try again later.');
      } else {
        throw ServerException(
            'Failed to get recipes list: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching recipes: $e');
      if (e is ServerException || e is UnauthorizedException) {
        rethrow;
      }
      throw ServerException('Network error: ${e.toString()}');
    }
  }

  @override
  Future<List<String>> getAutocompleteSuggestions({
    required String prefix,
  }) async {
    try {
      final uri =
          Uri.parse('$baseUrl/recipes/auto-complete').replace(queryParameters: {
        'prefix': prefix,
      });

      final response = await httpClient.client.get(uri, headers: _headers);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final results = data['results'] as List<dynamic>? ?? [];

        return results
            .map((item) => (item['display'] ?? item['search_value'] ?? '') as String)
            .where((s) => s.isNotEmpty)
            .toList();
      } else if (response.statusCode == 401) {
        throw UnauthorizedException('Invalid API key');
      } else if (response.statusCode == 429) {
        throw ServerException('Rate limit exceeded. Please try again later.');
      } else {
        return []; // Return empty list on error for autocomplete
      }
    } catch (e) {
      return []; // Return empty list on error for autocomplete
    }
  }

  @override
  Future<List<String>> getTags() async {
    try {
      final uri = Uri.parse('$baseUrl/tags/list');

      final response = await httpClient.client.get(uri, headers: _headers);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final results = data['results'] as List<dynamic>? ?? [];

        return results
            .map((item) => (item['display_name'] ?? item['name'] ?? '') as String)
            .where((s) => s.isNotEmpty)
            .toList();
      } else if (response.statusCode == 401) {
        throw UnauthorizedException('Invalid API key');
      } else if (response.statusCode == 429) {
        throw ServerException('Rate limit exceeded. Please try again later.');
      } else {
        throw ServerException('Failed to get tags: ${response.statusCode}');
      }
    } catch (e) {
      if (e is ServerException || e is UnauthorizedException) {
        rethrow;
      }
      throw ServerException('Network error: ${e.toString()}');
    }
  }
}
