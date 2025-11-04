import 'package:device_preview/device_preview.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:hotreload/core/application/app_state.dart';
import 'package:hotreload/core/network/http_client.dart';
import 'package:hotreload/features/recipes/data/datasources/recipes_local_datasource.dart';
import 'package:hotreload/features/recipes/data/datasources/recipes_remote_datasource.dart';
import 'package:hotreload/features/recipes/data/repository/recipes_repository_impl.dart';
import 'package:hotreload/features/recipes/domain/repository/recipes_repository.dart';
import 'package:hotreload/features/recipes/domain/usecases/get_recipe_details.dart';
import 'package:hotreload/features/recipes/domain/usecases/get_recipes_by_tag.dart';
import 'package:hotreload/features/recipes/domain/usecases/get_recipes_list.dart';
import 'package:hotreload/features/recipes/domain/usecases/search_recipes.dart';
import 'package:hotreload/features/recipes/presentation/providers/favorites_provider.dart';
import 'package:hotreload/features/recipes/presentation/providers/recipe_detail_provider.dart';
import 'package:hotreload/features/recipes/presentation/providers/recipes_provider.dart';
import 'package:hotreload/myapp.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'features/auth/presentation/providers/auth_notifier.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load environment variables
  await dotenv.load(fileName: ".env");

  // Initialize shared preferences
  final sharedPreferences = await SharedPreferences.getInstance();

  // Initialize app state
  final appState = AppState();

  // Dependency Injection - Following Dependency Inversion Principle
  // Data layer
  final httpClient = HttpClient();
  final recipesRemoteDataSource = RecipesRemoteDataSourceImpl(
    httpClient: httpClient,
  );
  final recipesLocalDataSource = RecipesLocalDataSourceImpl(
    sharedPreferences: sharedPreferences,
  );

  // Repository
  final RecipesRepository recipesRepository = RecipesRepositoryImpl(
    remoteDataSource: recipesRemoteDataSource,
    localDataSource: recipesLocalDataSource,
  );

  // Use cases
  final searchRecipes = SearchRecipes(repository: recipesRepository);
  final getRecipesList = GetRecipesList(repository: recipesRepository);
  final getRecipesByTag = GetRecipesByTag(repository: recipesRepository);
  final getRecipeDetails = GetRecipeDetails(repository: recipesRepository);

  runApp(
    DevicePreview(
      enabled: kDebugMode,
      builder: (context) => MultiProvider(
        providers: [
          // App state
          ChangeNotifierProvider(create: (_) => appState),

          // Auth
          ChangeNotifierProvider(create: (_) => AuthNotifier(appState)),

          // Recipes providers
          ChangeNotifierProvider(
            create: (_) => RecipesProvider(
              searchRecipesUseCase: searchRecipes,
              getRecipesListUseCase: getRecipesList,
              getRecipesByTagUseCase: getRecipesByTag,
            ),
          ),
          ChangeNotifierProvider(
            create: (_) => RecipeDetailProvider(
              getRecipeDetailsUseCase: getRecipeDetails,
            ),
          ),
          ChangeNotifierProvider(
            create: (_) => FavoritesProvider(
              localDataSource: recipesLocalDataSource,
            ),
          ),
        ],
        child: const MyApp(),
      ),
    ),
  );
}