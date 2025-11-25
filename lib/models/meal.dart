class Meal {
  final String id;
  final String name;
  final String thumbnail;
  final String? category;

  Meal({
    required this.id,
    required this.name,
    required this.thumbnail,
    this.category,
  });

  // Кога повикуваме filter.php?c={category}
  factory Meal.fromFilterJson(Map<String, dynamic> json, String category) {
    return Meal(
      id: json['idMeal'] as String,
      name: json['strMeal'] as String,
      thumbnail: json['strMealThumb'] as String,
      category: category,
    );
  }

  // Кога повикуваме search.php?s={query}
  factory Meal.fromSearchJson(Map<String, dynamic> json) {
    return Meal(
      id: json['idMeal'] as String,
      name: json['strMeal'] as String,
      thumbnail: json['strMealThumb'] as String,
      category: json['strCategory'] as String?,
    );
  }
}
