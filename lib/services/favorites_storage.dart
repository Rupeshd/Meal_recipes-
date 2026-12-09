import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/meal.dart';

class FavoritesStorage {
  static const String _key = 'favorites';

  // Its value goes up by 1 every time favorites change. The Favorites
  // screen listens to it and reloads its list automatically.
  static final ValueNotifier<int> changes = ValueNotifier<int>(0);

  // Read all saved meals from the device.
  Future<List<Meal>> loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getStringList(_key) ?? [];
    return stored
        .map((s) => Meal.fromJson(jsonDecode(s) as Map<String, dynamic>))
        .toList();
  }

  Future<void> _save(List<Meal> meals) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _key,
      meals.map((m) => jsonEncode(m.toJson())).toList(),
    );
  }

  Future<bool> isFavorite(String id) async {
    final meals = await loadFavorites();
    return meals.any((m) => m.id == id);
  }

  // Add if missing, remove if present. Returns the new state (true = saved).
  Future<bool> toggleFavorite(Meal meal) async {
    final meals = await loadFavorites();
    final exists = meals.any((m) => m.id == meal.id);
    if (exists) {
      meals.removeWhere((m) => m.id == meal.id);
    } else {
      meals.add(meal);
    }
    await _save(meals);
    changes.value++; // tell listeners (Favorites screen) to reload
    return !exists;
  }
}