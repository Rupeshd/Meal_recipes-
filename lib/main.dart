import 'package:flutter/material.dart';
import 'services/meal_api.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final api = MealApi();

  try {
    final categories = await api.getCategories();

    print('Categories loaded: ${categories.length}');

    for (final category in categories.take(5)) {
      print(category.name);
    }
  } catch (e) {
    print('API Error: $e');
  }

  runApp(const MaterialApp(
    home: Scaffold(
      body: Center(child: Text('API test complete')),
    ),
  ));
}