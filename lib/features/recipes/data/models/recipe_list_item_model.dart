import 'package:hotreload/features/recipes/domain/entities/recipe_list_item.dart';

/// Recipe list item model for data layer
/// Optimized for list views and search results
class RecipeListItemModel extends RecipeListItem {
  const RecipeListItemModel({
    required super.id,
    required super.name,
    super.description,
    super.thumbnailUrl,
    super.totalTimeMinutes,
    required super.tags,
    super.rating,
    super.numServings,
  });

  /// Factory constructor to create RecipeListItemModel from JSON
  /// Supports both Tasty API and gustar.io API formats
  factory RecipeListItemModel.fromJson(Map<String, dynamic> json) {
    // Handle time - gustar.io uses 'time' object, Tasty uses minutes
    int? totalTime;
    if (json['time'] != null) {
      // gustar.io format: {"hours": 0, "minutes": 30}
      final timeObj = json['time'];
      final hours = (timeObj['hours'] ?? 0) as int;
      final minutes = (timeObj['minutes'] ?? 0) as int;
      totalTime = (hours * 60) + minutes;
    } else {
      final cookTime = json['cook_time_minutes'] ?? 0;
      final prepTime = json['prep_time_minutes'] ?? 0;
      totalTime = json['total_time_minutes'] ?? (cookTime + prepTime);
    }

    // Handle ID - gustar.io uses string '_id', Tasty uses int 'id'
    final id = json['_id'] != null
        ? json['_id'].hashCode
        : (json['id'] ?? 0);

    // Handle name/title
    final name = json['title'] ?? json['name'] ?? '';

    // Handle image URLs
    final thumbnailUrl = json['image_urls'] != null && (json['image_urls'] as List).isNotEmpty
        ? json['image_urls'][0]
        : json['thumbnail_url'];

    // Handle tags/diet info - gustar.io uses 'diet' array
    List<String> tags = [];
    if (json['diet'] != null && json['diet'] is List) {
      tags = (json['diet'] as List).map((e) => e.toString()).toList();
    } else if (json['tags'] != null) {
      tags = (json['tags'] as List<dynamic>?)
              ?.map((t) => (t['display_name'] ?? t['name'] ?? t.toString()) as String)
              .toList() ??
          [];
    }

    // Handle portions/servings
    final numServings = json['portions'] ?? json['num_servings'];

    // Handle rating - gustar.io uses 'rating' object with 'ratingValue'
    double? rating;
    if (json['rating'] != null) {
      if (json['rating'] is Map) {
        // gustar.io format: {"ratingCount": 2, "ratingValue": 4.5}
        rating = (json['rating']['ratingValue'] as num?)?.toDouble();
      } else if (json['rating'] is num) {
        rating = (json['rating'] as num).toDouble();
      }
    } else if (json['user_ratings'] != null) {
      // Tasty API format
      rating = (json['user_ratings']['score'] as num?)?.toDouble();
    }

    return RecipeListItemModel(
      id: id,
      name: name,
      description: json['description'],
      thumbnailUrl: thumbnailUrl,
      totalTimeMinutes: totalTime != null && totalTime > 0 ? totalTime : null,
      tags: tags,
      rating: rating,
      numServings: numServings,
    );
  }

  /// Convert RecipeListItemModel to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'thumbnail_url': thumbnailUrl,
      'total_time_minutes': totalTimeMinutes,
      'tags': tags,
      'rating': rating,
      'num_servings': numServings,
    };
  }
}
