
import 'package:go_router/go_router.dart';
import 'package:hotreload/core/application/app_state.dart';
import 'package:hotreload/core/router/routes.dart';
import 'package:hotreload/features/home/presentation/pages/home_screen.dart';
import 'package:hotreload/features/profile/presentation/pages/profile_screen.dart';
import 'package:hotreload/features/register/presentation/pages/register_screen.dart';
import 'package:hotreload/features/auth/presentation/pages/splash_screen.dart';
import 'package:hotreload/features/recipes/presentation/pages/favorites_screen.dart';
import 'package:hotreload/features/recipes/presentation/pages/recipe_detail_screen.dart';
import 'package:hotreload/features/recipes/presentation/pages/recipes_screen.dart';
import 'package:provider/provider.dart';

import '../../features/auth/presentation/pages/login_screen.dart';

class AppRouter {
  final AppState appState;

  AppRouter({required this.appState});


  late final GoRouter router = GoRouter(
    initialLocation: AppRoutes.splashPath,
    refreshListenable: appState,
    routes: [
      GoRoute(
          path: AppRoutes.splashPath,
          name: AppRoutes.splash,
          builder: (context, state) => const SplashScreen()
      ),
      GoRoute(
          path: AppRoutes.loginPath,
          name: AppRoutes.login,
          builder: (context, state) => const LoginScreen()
      ),
      GoRoute(
          path: AppRoutes.registerPath,
          name: AppRoutes.register,
          builder: (context, state) => const RegisterScreen()
      ),
      GoRoute(
          path: AppRoutes.homePath,
          name: AppRoutes.home,
          builder: (context, state) => const HomeScreen(),
          routes: [
            GoRoute(
                path: AppRoutes.profilePath,
                name: AppRoutes.profile,
                builder: (context, state) {
                  final id = state.pathParameters['id']!;
                  return ProfileScreen(userId: id);
                }
            ),
          ]
      ),
      GoRoute(
        path: AppRoutes.recipesPath,
        name: AppRoutes.recipes,
        builder: (context, state) => const RecipesScreen(),
        routes: [
          GoRoute(
            path: ':id',
            name: AppRoutes.recipeDetail,
            builder: (context, state) {
              final id = state.pathParameters['id']!;
              return RecipeDetailScreen(recipeId: id);
            },
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.favoritesPath,
        name: AppRoutes.favorites,
        builder: (context, state) => const FavoritesScreen(),
      )
    ],
      redirect: (context, state) {
        final authStatus = appState.authStatus;
        final loc = state.matchedLocation;

        switch (authStatus) {
          case AuthStatus.unknown:
            // Solo redirige si no estamos ya en Splash
            return loc == AppRoutes.splashPath ? null : AppRoutes.splashPath;

          case AuthStatus.unauthenticated:
            // Si ya está en login o register, no redirigir
            if (loc == AppRoutes.loginPath || loc == AppRoutes.registerPath) {
              return null;
            }

            // Para todas las demás rutas (incluyendo splash y rutas protegidas), ir a login
            return AppRoutes.loginPath;

          case AuthStatus.authenticated:
            // Si está autenticado y está en login/register/splash, ir al home
            if (loc == AppRoutes.loginPath || loc == AppRoutes.registerPath || loc == AppRoutes.splashPath) {
              return AppRoutes.homePath;
            }
            return null;
        }
      }
  );
}