import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/favorites_storage.dart';
import '../services/meal_api.dart';
import '../widgets/safe_image.dart';
import '../widgets/state_views.dart';

// Full recipe. It receives a (possibly partial) Meal from the list,
// then loads the complete data with lookup.php using the meal's id.
class MealDetailScreen extends StatefulWidget {
  final Meal meal;

  const MealDetailScreen({super.key, required this.meal});

  @override
  State<MealDetailScreen> createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  final MealApi _api = MealApi();
  final FavoritesStorage _storage = FavoritesStorage();

  bool _loading = true;
  bool _error = false;
  Meal? _meal; // the full meal, null until loaded
  bool _isFavorite = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = false;
    });
    try {
      final full = await _api.fetchMealDetail(widget.meal.id);
      final fav = await _storage.isFavorite(widget.meal.id);
      if (!mounted) return;
      setState(() {
        _meal = full;
        _isFavorite = fav;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = true;
      });
    }
  }

  Future<void> _toggleFavorite() async {
    final meal = _meal;
    if (meal == null) return;
    final nowFavorite = await _storage.toggleFavorite(meal);
    if (!mounted) return;
    setState(() => _isFavorite = nowFavorite);
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    final meal = _meal;
    if (_error || meal == null) {
      return ErrorView(onRetry: _load);
    }
    final textTheme = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SafeImage(
            url: meal.imageUrl,
            width: double.infinity,
            height: 240,
          ),
        ),
        const SizedBox(height: 16),
        Text(meal.name,
            style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            Chip(
              avatar: const Icon(Icons.category, size: 18),
              label: Text(meal.category),
            ),
            Chip(
              avatar: const Icon(Icons.public, size: 18),
              label: Text(meal.area),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text('Ingredients', style: textTheme.titleLarge),
        const SizedBox(height: 8),
        for (final item in meal.ingredients)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Text('•  $item'),
          ),
        const SizedBox(height: 16),
        Text('Instructions', style: textTheme.titleLarge),
        const SizedBox(height: 8),
        Text(meal.instructions, style: const TextStyle(height: 1.5)),
        const SizedBox(height: 24),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.meal.name, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            tooltip: _isFavorite ? 'Remove from favorites' : 'Add to favorites',
            icon: Icon(
              _isFavorite ? Icons.favorite : Icons.favorite_border,
              color: _isFavorite ? Colors.red : null,
            ),
            // Disabled until the meal has loaded.
            onPressed: _meal == null ? null : _toggleFavorite,
          ),
        ],
      ),
      body: _buildBody(),
    );
  }
}