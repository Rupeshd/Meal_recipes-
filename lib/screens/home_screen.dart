import 'package:flutter/material.dart';

import '../app_config.dart';
import '../models/category.dart';
import '../models/meal.dart';
import '../services/favorites_storage.dart';
import '../services/meal_api.dart';
import '../widgets/about_dialog.dart';
import '../widgets/safe_image.dart';
import '../widgets/state_views.dart';
import 'meal_detail_screen.dart';
import 'meal_list_screen.dart';

// Home tab: search bar, quick actions, your favorites and all categories.
class HomeScreen extends StatefulWidget {
  // Provided by main.dart so Home can switch to the other tabs.
  final VoidCallback onOpenSearch;
  final VoidCallback onOpenFavorites;

  const HomeScreen({
    super.key,
    required this.onOpenSearch,
    required this.onOpenFavorites,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final MealApi _api = MealApi();
  final FavoritesStorage _storage = FavoritesStorage();

  // The three states of the screen: loading, error, or data.
  bool _loading = true;
  bool _error = false;
  List<Category> _categories = [];
  List<Meal> _favorites = [];

  @override
  void initState() {
    super.initState();
    _load();
    _loadFavorites();
    // Refresh the favorites row whenever a heart is toggled.
    FavoritesStorage.changes.addListener(_loadFavorites);
  }

  @override
  void dispose() {
    FavoritesStorage.changes.removeListener(_loadFavorites);
    super.dispose();
  }

  Future<void> _load({bool silent = false}) async {
    if (!silent) {
      setState(() {
        _loading = true;
        _error = false;
      });
    }
    try {
      final categories = await _api.fetchCategories();
      if (!mounted) return;
      setState(() {
        _categories = categories;
        _loading = false;
        _error = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = true;
      });
    }
  }

  Future<void> _loadFavorites() async {
    final favorites = await _storage.loadFavorites();
    if (!mounted) return;
    setState(() => _favorites = favorites);
  }

  void _openMeal(Meal meal) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => MealDetailScreen(meal: meal)),
    );
  }

  // Bonus: open a random recipe.
  Future<void> _openRandom() async {
    try {
      final meal = await _api.fetchRandomMeal();
      if (!mounted) return;
      _openMeal(meal);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not load a random meal. Check your connection.')),
      );
    }
  }

  void _toggleDarkMode() {
    themeModeNotifier.value =
        themeModeNotifier.value == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
  }

  // ---------- small building blocks ----------

  // A fake search field. Tapping it opens the Search tab.
  Widget _buildSearchBar() {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: Material(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: widget.onOpenSearch,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Icon(Icons.search, color: scheme.onSurfaceVariant),
                const SizedBox(width: 12),
                Text(
                  'Search recipes...',
                  style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 16),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // A scrollable row of round-icon buttons.
  Widget _buildQuickActions() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.only(left: 16),
      child: Row(
        children: [
          _QuickAction(
            icon: Icons.casino_outlined,
            label: 'Surprise',
            onTap: _openRandom,
          ),
          _QuickAction(
            icon: Icons.favorite_border,
            label: 'Faves',
            onTap: widget.onOpenFavorites,
          ),
          _QuickAction(
            icon: Icons.brightness_6,
            label: 'Dark mode',
            onTap: _toggleDarkMode,
          ),
          _QuickAction(
            icon: Icons.info_outline,
            label: 'About',
            onTap: () => showAboutAppDialog(context),
          ),
        ],
      ),
    );
  }

  // Section title row: icon + title (+ optional "Show all").
  Widget _sectionHeader(IconData icon, String title, {VoidCallback? onShowAll}) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 8, 12),
      child: Row(
        children: [
          Icon(icon, size: 24),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
          if (onShowAll != null)
            TextButton(
              onPressed: onShowAll,
              child: Text('Show all',
                  style: TextStyle(color: scheme.primary, fontSize: 16)),
            ),
        ],
      ),
    );
  }

  // One recipe card in the horizontal favorites row.
  Widget _buildFavoriteTile(Meal meal) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: 170,
      child: Card(
        margin: EdgeInsets.zero,
        elevation: 0,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: scheme.outlineVariant),
        ),
        child: InkWell(
          onTap: () => _openMeal(meal),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    SafeImage(url: meal.imageUrl),
                    const Positioned(
                      top: 8,
                      right: 8,
                      child: CircleAvatar(
                        radius: 14,
                        backgroundColor: Colors.white,
                        child: Icon(Icons.favorite, size: 16, color: Colors.red),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(10),
                child: Text(
                  meal.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context)
                      .textTheme
                      .titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // One category card in the grid.
  Widget _buildCategoryCard(Category category) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => MealListScreen(category: category.name),
            ),
          );
        },
        child: Column(
          children: [
            // Soft colored area behind the category picture.
            Expanded(
              child: Container(
                width: double.infinity,
                color: scheme.primaryContainer,
                padding: const EdgeInsets.all(10),
                child: SafeImage(url: category.imageUrl, fit: BoxFit.contain),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
              child: Text(
                category.name,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Everything above the category grid.
  Widget _buildTop() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSearchBar(),
        _buildQuickActions(),
        if (_favorites.isNotEmpty) ...[
          _sectionHeader(Icons.favorite_border, 'Your favorites',
              onShowAll: widget.onOpenFavorites),
          SizedBox(
            height: 200,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _favorites.length,
              separatorBuilder: (context, index) => const SizedBox(width: 12),
              itemBuilder: (context, index) => _buildFavoriteTile(_favorites[index]),
            ),
          ),
        ],
        _sectionHeader(Icons.grid_view_rounded, 'Categories'),
      ],
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error) {
      return ErrorView(onRetry: _load);
    }
    // One scrolling page: the top section, then the grid of categories.
    return RefreshIndicator(
      onRefresh: () => _load(silent: true),
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _buildTop()),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                childAspectRatio: 0.95,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) => _buildCategoryCard(_categories[index]),
                childCount: _categories.length,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(appName)),
      body: _buildBody(),
    );
  }
}

// A rounded button with an icon in a colored circle and a label below.
class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: SizedBox(
        width: 88,
        height: 92,
        child: Card(
          margin: EdgeInsets.zero,
          elevation: 0,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(color: scheme.outlineVariant),
          ),
          child: InkWell(
            onTap: onTap,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: scheme.primaryContainer,
                  child: Icon(icon, color: scheme.primary),
                ),
                const SizedBox(height: 8),
                Text(
                  label,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}