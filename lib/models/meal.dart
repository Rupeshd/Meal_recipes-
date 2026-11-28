class Meal {
  final String id;
  final String name;
  final String imageUrl;
  final String category;
  final String area;
  final String instructions;
  final List<String> ingredients;
  final String youtubeUrl;

  const Meal({
    required this.id,
    required this.name,
    required this.imageUrl,
    this.category = '',
    this.area = '',
    this.instructions = '',
    this.ingredients = const [],
    this.youtubeUrl = '',
  });

  // Convert JSON data into a Meal object.
  factory Meal.fromJson(Map<String, dynamic> json) {
    final List<String> ingredients = [];

    // TheMealDB provides ingredients in 20 separate fields.
    for (int i = 1; i <= 20; i++) {
      final ingredient = json['strIngredient$i'];
      final measure = json['strMeasure$i'];

      if (ingredient != null && ingredient.toString().trim().isNotEmpty) {
        final name = ingredient.toString().trim();
        final amount = measure?.toString().trim() ?? '';

        ingredients.add(amount.isEmpty ? name : '$amount $name');
      }
    }

    return Meal(
      id: json['idMeal']?.toString() ?? '',
      name: json['strMeal'] ?? '',
      imageUrl: json['strMealThumb'] ?? '',
      category: json['strCategory'] ?? '',
      area: json['strArea'] ?? '',
      instructions: json['strInstructions'] ?? '',
      ingredients: ingredients,
      youtubeUrl: json['strYoutube'] ?? '',
    );
  }

  // Convert a Meal into a Map so it can be saved as JSON (used by favorites).
  Map<String, dynamic> toJson() => {
        'idMeal': id,
        'strMeal': name,
        'strMealThumb': imageUrl,
      };
}