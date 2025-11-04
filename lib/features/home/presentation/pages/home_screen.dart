import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:hotreload/core/router/routes.dart';
import 'package:hotreload/features/recipes/presentation/providers/favorites_provider.dart';
import 'package:provider/provider.dart';

/// Home screen with navigation to main features
/// Provides a dashboard-like experience
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Text(
                'Bienvenido',
                style: theme.textTheme.headlineLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ).animate().fadeIn(duration: 300.ms).slideX(begin: -0.1, end: 0),

              const SizedBox(height: 8),

              Text(
                'Descubre deliciosas recetas',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ).animate().fadeIn(duration: 400.ms, delay: 100.ms),

              const SizedBox(height: 32),

              // Main features grid
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                children: [
                  _FeatureCard(
                    icon: Icons.restaurant_menu,
                    title: 'Explorar Recetas',
                    subtitle: 'Busca y descubre',
                    color: colorScheme.primaryContainer,
                    onColor: colorScheme.onPrimaryContainer,
                    onTap: () => context.push(AppRoutes.recipesPath),
                  ).animate().fadeIn(duration: 500.ms, delay: 200.ms).scale(),

                  _FeatureCard(
                    icon: Icons.favorite,
                    title: 'Favoritos',
                    subtitle: _buildFavoritesSubtitle(context),
                    color: colorScheme.secondaryContainer,
                    onColor: colorScheme.onSecondaryContainer,
                    onTap: () => context.push(AppRoutes.favoritesPath),
                  ).animate().fadeIn(duration: 500.ms, delay: 300.ms).scale(),

                  _FeatureCard(
                    icon: Icons.person,
                    title: 'Perfil',
                    subtitle: 'Mi cuenta',
                    color: colorScheme.tertiaryContainer,
                    onColor: colorScheme.onTertiaryContainer,
                    onTap: () {
                      // Navigate to profile
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Función de perfil disponible próximamente'),
                        ),
                      );
                    },
                  ).animate().fadeIn(duration: 500.ms, delay: 400.ms).scale(),

                  _FeatureCard(
                    icon: Icons.settings,
                    title: 'Configuración',
                    subtitle: 'Ajustes',
                    color: colorScheme.surfaceContainerHighest,
                    onColor: colorScheme.onSurface,
                    onTap: () {
                      // Navigate to settings
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Configuración disponible próximamente'),
                        ),
                      );
                    },
                  ).animate().fadeIn(duration: 500.ms, delay: 500.ms).scale(),
                ],
              ),

              const SizedBox(height: 32),

              // Quick access section
              Text(
                'Acceso rápido',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ).animate().fadeIn(duration: 600.ms, delay: 600.ms),

              const SizedBox(height: 16),

              _QuickAccessTile(
                icon: Icons.search,
                title: 'Buscar recetas',
                subtitle: 'Encuentra la receta perfecta',
                onTap: () => context.push(AppRoutes.recipesPath),
              ).animate().fadeIn(duration: 700.ms, delay: 700.ms).slideX(begin: -0.1, end: 0),

              const SizedBox(height: 12),

              _QuickAccessTile(
                icon: Icons.trending_up,
                title: 'Recetas populares',
                subtitle: 'Las más buscadas',
                onTap: () => context.push(AppRoutes.recipesPath),
              ).animate().fadeIn(duration: 700.ms, delay: 800.ms).slideX(begin: -0.1, end: 0),
            ],
          ),
        ),
      ),
    );
  }

  String _buildFavoritesSubtitle(BuildContext context) {
    final count = context.watch<FavoritesProvider>().favoritesCount;
    return count > 0 ? '$count guardadas' : 'Mis favoritas';
  }
}

/// Feature card widget for home screen
class _FeatureCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final Color onColor;
  final VoidCallback onTap;

  const _FeatureCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: color,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 48,
                color: onColor,
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: onColor,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 12,
                  color: onColor.withOpacity(0.8),
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Quick access tile widget
class _QuickAccessTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _QuickAccessTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: colorScheme.outlineVariant,
          width: 1,
        ),
      ),
      child: ListTile(
        leading: Icon(icon, color: colorScheme.primary),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: Icon(Icons.arrow_forward_ios, size: 16, color: colorScheme.onSurfaceVariant),
        onTap: onTap,
      ),
    );
  }
}