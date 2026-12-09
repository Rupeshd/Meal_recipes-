import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/favorites_storage.dart';
import '../widgets/meal_card.dart';
import '../widgets/state_views.dart';
import '../screens/meal_detail_screen.dart';

// Favorites tab: meals saved on the device.
class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  final FavoritesStorage _storage = FavoritesStorage();

  bool _loading = true;
  List<Meal> _favorites = [];

  @override
  void initState() {
    super.initState();
    _load();
    // Reload whenever a heart is toggled anywhere in the app.
    FavoritesStorage.changes.addListener(_load);
  }

  @override
  void dispose() {
    FavoritesStorage.changes.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    final favorites = await _storage.loadFavorites();
    if (!mounted) return;
    setState(() {
      _favorites = favorites;
      _loading = false;
    });
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_favorites.isEmpty) {
      return const MessageView(
        icon: Icons.favorite_border,
        message: 'No favorites yet.\nTap the heart on a recipe to save it.',
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: _favorites.length,
      itemBuilder: (context, index) {
        final meal = _favorites[index];
        return MealCard(
          meal: meal,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => MealDetailScreen(meal: meal)),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Favorites')),
      body: _buildBody(),
    );
  }
}