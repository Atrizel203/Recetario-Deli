import 'package:equatable/equatable.dart';

/// Recipe entity representing a recipe in the domain layer
/// This follows Clean Architecture principles by keeping business logic
/// independent of external frameworks
class Recipe extends Equatable {
  final int id;
  final String name;
  final String description;
  final String? thumbnailUrl;
  final String? videoUrl;
  final int? cookTimeMinutes;
  final int? prepTimeMinutes;
  final int? servings;
  final List<Instruction> instructions;
  final List<RecipeSection> sections;
  final List<String> tags;
  final NutritionInfo? nutrition;
  final double? rating;
  final int? numServings;

  const Recipe({
    required this.id,
    required this.name,
    required this.description,
    this.thumbnailUrl,
    this.videoUrl,
    this.cookTimeMinutes,
    this.prepTimeMinutes,
    this.servings,
    required this.instructions,
    required this.sections,
    required this.tags,
    this.nutrition,
    this.rating,
    this.numServings,
  });

  int get totalTimeMinutes =>
      (cookTimeMinutes ?? 0) + (prepTimeMinutes ?? 0);

  @override
  List<Object?> get props => [
        id,
        name,
        description,
        thumbnailUrl,
        videoUrl,
        cookTimeMinutes,
        prepTimeMinutes,
        servings,
        instructions,
        sections,
        tags,
        nutrition,
        rating,
        numServings,
      ];
}

/// Instruction entity for recipe steps
class Instruction extends Equatable {
  final int position;
  final String displayText;
  final int? startTime;
  final int? endTime;

  const Instruction({
    required this.position,
    required this.displayText,
    this.startTime,
    this.endTime,
  });

  @override
  List<Object?> get props => [position, displayText, startTime, endTime];
}

/// Recipe section containing ingredients
class RecipeSection extends Equatable {
  final String? name;
  final List<Ingredient> components;

  const RecipeSection({
    this.name,
    required this.components,
  });

  @override
  List<Object?> get props => [name, components];
}

/// Ingredient entity
class Ingredient extends Equatable {
  final int id;
  final String rawText;
  final String? extraComment;
  final String ingredient;
  final int position;

  const Ingredient({
    required this.id,
    required this.rawText,
    this.extraComment,
    required this.ingredient,
    required this.position,
  });

  @override
  List<Object?> get props => [id, rawText, extraComment, ingredient, position];
}

/// Nutrition information entity
class NutritionInfo extends Equatable {
  final int? calories;
  final int? fat;
  final int? carbohydrates;
  final int? protein;
  final int? sugar;
  final int? fiber;

  const NutritionInfo({
    this.calories,
    this.fat,
    this.carbohydrates,
    this.protein,
    this.sugar,
    this.fiber,
  });

  @override
  List<Object?> get props =>
      [calories, fat, carbohydrates, protein, sugar, fiber];
}
