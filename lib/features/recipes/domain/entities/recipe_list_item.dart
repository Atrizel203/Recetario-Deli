import 'package:equatable/equatable.dart';

/// Simplified recipe entity for list views
/// Following the Single Responsibility Principle (SRP)
/// This entity is optimized for displaying recipe lists
class RecipeListItem extends Equatable {
  final int id;
  final String name;
  final String? description;
  final String? thumbnailUrl;
  final int? totalTimeMinutes;
  final List<String> tags;
  final double? rating;
  final int? numServings;

  const RecipeListItem({
    required this.id,
    required this.name,
    this.description,
    this.thumbnailUrl,
    this.totalTimeMinutes,
    required this.tags,
    this.rating,
    this.numServings,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        description,
        thumbnailUrl,
        totalTimeMinutes,
        tags,
        rating,
        numServings,
      ];
}
