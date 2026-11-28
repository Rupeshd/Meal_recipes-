class Category {
  final String id;
  final String name;
  final String imageUrl;
  final String description;

  const Category({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.description,
  });

  // Convert JSON data into a Category object.
  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['idCategory']?.toString() ?? '',
      name: json['strCategory'] ?? '',
      imageUrl: json['strCategoryThumb'] ?? '',
      description: json['strCategoryDescription'] ?? '',
    );
  }
}