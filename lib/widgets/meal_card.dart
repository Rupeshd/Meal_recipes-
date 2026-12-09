import 'package:flutter/material.dart';

import '../models/meal.dart';
import 'safe_image.dart';

// One row: thumbnail + meal name. Used by the Meal list,
// Search and Favorites screens so the design stays identical.
class MealCard extends StatelessWidget {
  final Meal meal;
  final VoidCallback onTap;

  const MealCard({super.key, required this.meal, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: onTap,
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: SafeImage(url: meal.imageUrl, width: 56, height: 56),
        ),
        title: Text(meal.name, maxLines: 2, overflow: TextOverflow.ellipsis),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}