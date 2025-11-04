import 'package:hotreload/features/recipes/domain/entities/recipe.dart';

/// Recipe model for data layer
/// Handles JSON serialization/deserialization
/// Follows the Dependency Rule: Data layer depends on Domain layer
class RecipeModel extends Recipe {
  const RecipeModel({
    required super.id,
    required super.name,
    required super.description,
    super.thumbnailUrl,
    super.videoUrl,
    super.cookTimeMinutes,
    super.prepTimeMinutes,
    super.servings,
    required super.instructions,
    required super.sections,
    required super.tags,
    super.nutrition,
    super.rating,
    super.numServings,
  });

  /// Factory constructor to create RecipeModel from JSON
  /// Supports both Tasty API and gustar.io API formats
  factory RecipeModel.fromJson(Map<String, dynamic> json) {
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

    // Handle time - gustar.io uses 'totalTime' in seconds, Tasty uses minutes
    int? cookTime;
    int? prepTime;
    if (json['totalTime'] != null) {
      // gustar.io returns totalTime in seconds
      final totalSeconds = (json['totalTime'] as num).toInt();
      cookTime = (totalSeconds / 60).round();
      prepTime = 0;
    } else {
      cookTime = json['cook_time_minutes'];
      prepTime = json['prep_time_minutes'];
    }

    // Handle instructions - gustar.io uses 'ingredients' array with 'name' field
    List<InstructionModel> instructions = [];
    if (json['instructions'] != null && json['instructions'] is List) {
      instructions = (json['instructions'] as List)
          .map((i) => InstructionModel.fromJson(i))
          .toList();
    }

    // Handle sections/ingredients - gustar.io has different structure
    List<RecipeSectionModel> sections = [];
    if (json['sections'] != null) {
      sections = (json['sections'] as List)
          .map((s) => RecipeSectionModel.fromJson(s))
          .toList();
    } else if (json['ingredients'] != null) {
      // gustar.io format: create a single section from ingredients
      sections = [
        RecipeSectionModel(
          name: null,
          components: (json['ingredients'] as List)
              .map((i) => IngredientModel.fromGustarIO(i))
              .toList(),
        ),
      ];
    }

    // Handle tags/diet
    List<String> tags = [];
    if (json['diet'] != null && json['diet'] is List) {
      tags = (json['diet'] as List).map((e) => e.toString()).toList();
    } else if (json['tags'] != null) {
      tags = (json['tags'] as List<dynamic>?)
              ?.map((t) => (t['display_name'] ?? t['name'] ?? t.toString()) as String)
              .toList() ??
          [];
    }
    if (json['keywords'] != null) {
      final keywords = json['keywords'].toString().split(',');
      tags.addAll(keywords.map((k) => k.trim()));
    }

    // Handle nutrition - gustar.io uses 'nutrition' with 'kcal'
    NutritionInfoModel? nutrition;
    if (json['nutrition'] != null) {
      if (json['nutrition']['kcal'] != null) {
        // gustar.io format
        nutrition = NutritionInfoModel(
          calories: (json['nutrition']['kcal'] as num?)?.toInt(),
        );
      } else {
        nutrition = NutritionInfoModel.fromJson(json['nutrition']);
      }
    }

    // Handle rating
    double? rating;
    if (json['rating'] != null) {
      if (json['rating'] is Map) {
        rating = (json['rating']['ratingValue'] as num?)?.toDouble();
      } else if (json['rating'] is num) {
        rating = (json['rating'] as num).toDouble();
      }
    } else if (json['user_ratings'] != null) {
      rating = (json['user_ratings']['score'] as num?)?.toDouble();
    }

    // Handle servings/portions
    final servings = json['portions'] ?? json['num_servings'];

    return RecipeModel(
      id: id,
      name: name,
      description: json['description'] ?? '',
      thumbnailUrl: thumbnailUrl,
      videoUrl: json['video_url'] ?? json['original_video_url'],
      cookTimeMinutes: cookTime,
      prepTimeMinutes: prepTime,
      servings: servings,
      instructions: instructions,
      sections: sections,
      tags: tags,
      nutrition: nutrition,
      rating: rating,
      numServings: servings,
    );
  }

  /// Convert RecipeModel to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'thumbnail_url': thumbnailUrl,
      'video_url': videoUrl,
      'cook_time_minutes': cookTimeMinutes,
      'prep_time_minutes': prepTimeMinutes,
      'num_servings': servings,
      'instructions':
          instructions.map((i) => (i as InstructionModel).toJson()).toList(),
      'sections':
          sections.map((s) => (s as RecipeSectionModel).toJson()).toList(),
      'tags': tags,
      'nutrition': nutrition != null
          ? (nutrition as NutritionInfoModel).toJson()
          : null,
      'rating': rating,
    };
  }
}

/// Instruction model for data layer
class InstructionModel extends Instruction {
  const InstructionModel({
    required super.position,
    required super.displayText,
    super.startTime,
    super.endTime,
  });

  factory InstructionModel.fromJson(Map<String, dynamic> json) {
    return InstructionModel(
      position: json['position'] ?? 0,
      displayText: json['display_text'] ?? '',
      startTime: json['start_time'],
      endTime: json['end_time'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'position': position,
      'display_text': displayText,
      'start_time': startTime,
      'end_time': endTime,
    };
  }
}

/// Recipe section model for data layer
class RecipeSectionModel extends RecipeSection {
  const RecipeSectionModel({
    super.name,
    required super.components,
  });

  factory RecipeSectionModel.fromJson(Map<String, dynamic> json) {
    return RecipeSectionModel(
      name: json['name'],
      components: (json['components'] as List<dynamic>?)
              ?.map((c) => IngredientModel.fromJson(c))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'components':
          components.map((c) => (c as IngredientModel).toJson()).toList(),
    };
  }
}

/// Ingredient model for data layer
class IngredientModel extends Ingredient {
  const IngredientModel({
    required super.id,
    required super.rawText,
    super.extraComment,
    required super.ingredient,
    required super.position,
  });

  factory IngredientModel.fromJson(Map<String, dynamic> json) {
    return IngredientModel(
      id: json['id'] ?? 0,
      rawText: json['raw_text'] ?? '',
      extraComment: json['extra_comment'],
      ingredient: json['ingredient']?['name'] ?? json['ingredient'] ?? '',
      position: json['position'] ?? 0,
    );
  }

  /// Factory constructor for gustar.io API format
  /// gustar.io ingredients have: {"name": "Milch", "amount": "125", "unit": "ml"}
  factory IngredientModel.fromGustarIO(Map<String, dynamic> json) {
    final name = json['name'] ?? '';
    final amount = json['amount'] ?? '';
    final unit = json['unit'] ?? '';

    // Build raw text from components
    final rawText = amount.isNotEmpty && unit.isNotEmpty
        ? '$amount $unit $name'
        : name;

    return IngredientModel(
      id: name.hashCode,
      rawText: rawText,
      extraComment: null,
      ingredient: name,
      position: 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'raw_text': rawText,
      'extra_comment': extraComment,
      'ingredient': ingredient,
      'position': position,
    };
  }
}

/// Nutrition info model for data layer
class NutritionInfoModel extends NutritionInfo {
  const NutritionInfoModel({
    super.calories,
    super.fat,
    super.carbohydrates,
    super.protein,
    super.sugar,
    super.fiber,
  });

  factory NutritionInfoModel.fromJson(Map<String, dynamic> json) {
    return NutritionInfoModel(
      calories: json['calories']?.toInt(),
      fat: json['fat']?.toInt(),
      carbohydrates: json['carbohydrates']?.toInt(),
      protein: json['protein']?.toInt(),
      sugar: json['sugar']?.toInt(),
      fiber: json['fiber']?.toInt(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'calories': calories,
      'fat': fat,
      'carbohydrates': carbohydrates,
      'protein': protein,
      'sugar': sugar,
      'fiber': fiber,
    };
  }
}
