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

  // Section heading used for "Ingredients" and "Instructions".
  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 12),
      child: Text(
        text,
        style: Theme.of(context)
            .textTheme
            .titleLarge
            ?.copyWith(fontWeight: FontWeight.w700),
      ),
    );
  }

  // Everything below the big picture: name, chips, ingredients, instructions.
  Widget _buildContent() {
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.all(48),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    final meal = _meal;
    if (_error || meal == null) {
      return SizedBox(height: 320, child: ErrorView(onRetry: _load));
    }

    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    // The API separates instruction paragraphs with line breaks.
    final steps = meal.instructions
        .split(RegExp(r'[\r\n]+'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            meal.name,
            style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (meal.category.isNotEmpty)
                Chip(
                  avatar: const Icon(Icons.category_outlined, size: 18),
                  label: Text(meal.category),
                  backgroundColor: scheme.primaryContainer,
                  side: BorderSide.none,
                ),
              if (meal.area.isNotEmpty)
                Chip(
                  avatar: const Icon(Icons.public, size: 18),
                  label: Text(meal.area),
                  backgroundColor: scheme.secondaryContainer,
                  side: BorderSide.none,
                ),
            ],
          ),
          _sectionTitle('Ingredients'),
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: scheme.outlineVariant),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  for (final item in meal.ingredients)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.check_circle_outline,
                              size: 20, color: scheme.primary),
                          const SizedBox(width: 10),
                          Expanded(child: Text(item)),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          _sectionTitle('Instructions'),
          for (final step in steps)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(step, style: const TextStyle(height: 1.6)),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Big picture on top that shrinks into the app bar when you scroll.
          // It uses the image from the list, so it shows before the data loads.
          SliverAppBar(
            pinned: true,
            expandedHeight: 300,
            leading: Padding(
              padding: const EdgeInsets.all(6),
              child: IconButton.filledTonal(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: IconButton.filledTonal(
                  tooltip:
                      _isFavorite ? 'Remove from favorites' : 'Add to favorites',
                  icon: Icon(
                    _isFavorite ? Icons.favorite : Icons.favorite_border,
                    color: _isFavorite ? Colors.red : null,
                  ),
                  // Disabled until the meal has loaded.
                  onPressed: _meal == null ? null : _toggleFavorite,
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: SafeImage(url: widget.meal.imageUrl),
            ),
          ),
          SliverToBoxAdapter(child: _buildContent()),
        ],
      ),
    );
  }
}