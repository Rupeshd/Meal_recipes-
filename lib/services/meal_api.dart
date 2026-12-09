import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/category.dart';
import '../models/meal.dart';

// Every network call of the app lives in this one class.
class MealApi {
  static const String baseUrl = 'https://www.themealdb.com/api/json/v1/1';

  // Shared helper: GET a path, check the status, return decoded JSON.
  // Any failure (no internet, timeout, bad status, bad JSON) throws,
  // and the screens catch it to show the error message + Retry button.
  Future<Map<String, dynamic>> _get(String path) async {
    final response = await http
        .get(Uri.parse('$baseUrl$path'))
        .timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw Exception('Server error (${response.statusCode})');
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  // The API returns {"meals": null} when nothing is found.
  // Turn that into an empty list instead of crashing.
  List<Meal> _parseMeals(Map<String, dynamic> data) {
    final list = data['meals'];
    if (list == null) return [];
    return (list as List)
        .map((j) => Meal.fromJson(j as Map<String, dynamic>))
        .toList();
  }

  Future<List<Category>> fetchCategories() async {
    final data = await _get('/categories.php');
    final list = (data['categories'] as List?) ?? [];
    return list
        .map((j) => Category.fromJson(j as Map<String, dynamic>))
        .toList();
  }

  Future<List<Meal>> fetchMealsByCategory(String category) async {
    final data = await _get('/filter.php?c=${Uri.encodeComponent(category)}');
    return _parseMeals(data);
  }

  Future<Meal> fetchMealDetail(String id) async {
    final data = await _get('/lookup.php?i=${Uri.encodeComponent(id)}');
    final meals = _parseMeals(data);
    if (meals.isEmpty) throw Exception('Meal not found');
    return meals.first;
  }

  Future<List<Meal>> searchMeals(String query) async {
    final data = await _get('/search.php?s=${Uri.encodeComponent(query)}');
    return _parseMeals(data);
  }

  // Bonus: one random meal.
  Future<Meal> fetchRandomMeal() async {
    final data = await _get('/random.php');
    final meals = _parseMeals(data);
    if (meals.isEmpty) throw Exception('No meal returned');
    return meals.first;
  }
}