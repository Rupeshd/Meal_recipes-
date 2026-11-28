
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_keys.dart';
import '../models/category.dart';
import '../models/meal.dart';

class MealApi {
  static const String _baseUrl = 'www.themealdb.com';

  // Reusable HTTP GET method
  Future<Map<String, dynamic>> _get(
    String endpoint, [
    Map<String, String>? queryParameters,
  ]) async {
    final uri = Uri.https(
      _baseUrl,
      '/api/json/v1/$mealDbApiKey/$endpoint',
      queryParameters,
    );

    final response = await http.get(uri).timeout(
      const Duration(seconds: 15),
    );

    if (response.statusCode != 200) {
      throw Exception(
        'API request failed: ${response.statusCode}',
      );
    }

    final data = jsonDecode(response.body);

    if (data is! Map<String, dynamic>) {
      throw const FormatException('Invalid API response');
    }

    return data;
  }

  // Get all categories
  Future<List<Category>> getCategories() async {
    final data = await _get('categories.php');

    final categories = data['categories'];

    if (categories == null) return [];

    return (categories as List)
        .map((item) => Category.fromJson(item))
        .toList();
  }

  // Get meals by category
  Future<List<Meal>> getMealsByCategory(
    String category,
  ) async {
    final data = await _get(
      'filter.php',
      {'c': category},
    );

    final meals = data['meals'];

    if (meals == null) return [];

    return (meals as List)
        .map((item) => Meal.fromJson(item))
        .toList();
  }

  // Get complete meal details
  Future<Meal?> getMealDetails(String mealId) async {
    final data = await _get(
      'lookup.php',
      {'i': mealId},
    );

    final meals = data['meals'];

    if (meals == null || (meals as List).isEmpty) {
      return null;
    }

    return Meal.fromJson(meals.first);
  }

  // Search meals by name
  Future<List<Meal>> searchMeals(String query) async {
    final data = await _get(
      'search.php',
      {'s': query},
    );

    final meals = data['meals'];

    if (meals == null) return [];

    return (meals as List)
        .map((item) => Meal.fromJson(item))
        .toList();
  }
}
