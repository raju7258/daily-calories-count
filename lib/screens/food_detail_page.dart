import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nourisheye/models/food_item.dart';

class FoodDetailPage extends StatelessWidget {
  final FoodItem foodItem;

  const FoodDetailPage({super.key, required this.foodItem});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Food Details'),
        backgroundColor: theme.appBarTheme.backgroundColor,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FoodImageCard(foodItem: foodItem),
            const SizedBox(height: 20),
            FoodInfoCard(foodItem: foodItem),
            const SizedBox(height: 20),
            NutritionBreakdownCard(foodItem: foodItem),
            const SizedBox(height: 20),
            MacroDistributionCard(foodItem: foodItem),
          ],
        ),
      ),
    );
  }
}

class FoodImageCard extends StatelessWidget {
  final FoodItem foodItem;

  const FoodImageCard({super.key, required this.foodItem});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildFoodImage(theme),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  foodItem.name,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.schedule,
                      size: 16,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      DateFormat('MMM dd, yyyy • h:mm a').format(foodItem.timestamp),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      Icons.straighten,
                      size: 16,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      foodItem.servingSize,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFoodImage(ThemeData theme) {
    // Check if the imagePath is a URL (S3) or local file path
    final bool isNetworkImage = foodItem.imagePath.startsWith('http://') || 
                               foodItem.imagePath.startsWith('https://');
    
    if (isNetworkImage) {
      return Image.network(
        foodItem.imagePath,
        width: double.infinity,
        height: 200,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => Container(
          width: double.infinity,
          height: 200,
          color: theme.colorScheme.surfaceContainerHighest,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.broken_image_outlined,
                size: 48,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
              ),
              const SizedBox(height: 8),
              Text(
                'Image unavailable',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                ),
              ),
            ],
          ),
        ),
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Container(
            width: double.infinity,
            height: 200,
            color: theme.colorScheme.surfaceContainerHighest,
            child: Center(
              child: CircularProgressIndicator(
                value: loadingProgress.expectedTotalBytes != null
                    ? loadingProgress.cumulativeBytesLoaded /
                      loadingProgress.expectedTotalBytes!
                    : null,
              ),
            ),
          );
        },
      );
    } else {
      // Local file image
      final file = File(foodItem.imagePath);
      if (file.existsSync()) {
        return Image.file(
          file,
          width: double.infinity,
          height: 200,
          fit: BoxFit.cover,
        );
      } else {
        return Container(
          width: double.infinity,
          height: 200,
          color: theme.colorScheme.surfaceContainerHighest,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.restaurant,
                size: 48,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
              ),
              const SizedBox(height: 8),
              Text(
                'No image available',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                ),
              ),
            ],
          ),
        );
      }
    }
  }
}

class FoodInfoCard extends StatelessWidget {
  final FoodItem foodItem;

  const FoodInfoCard({super.key, required this.foodItem});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.local_fire_department, color: Colors.orange),
                const SizedBox(width: 8),
                Text(
                  'Calorie Information',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Center(
              child: Column(
                children: [
                  Text(
                    foodItem.calories.toStringAsFixed(0),
                    style: theme.textTheme.displayMedium?.copyWith(
                      color: Colors.orange,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Calories',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class NutritionBreakdownCard extends StatelessWidget {
  final FoodItem foodItem;

  const NutritionBreakdownCard({super.key, required this.foodItem});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.analytics, color: Colors.blue),
                const SizedBox(width: 8),
                Text(
                  'Nutrition Breakdown',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            NutritionRow(
              label: 'Protein',
              value: '${foodItem.protein.toStringAsFixed(1)} g',
              color: Colors.blue,
              percentage: _calculateProteinPercentage(foodItem),
            ),
            const SizedBox(height: 12),
            NutritionRow(
              label: 'Carbohydrates',
              value: '${foodItem.carbs.toStringAsFixed(1)} g',
              color: Colors.green,
              percentage: _calculateCarbPercentage(foodItem),
            ),
            const SizedBox(height: 12),
            NutritionRow(
              label: 'Fat',
              value: '${foodItem.fat.toStringAsFixed(1)} g',
              color: Colors.purple,
              percentage: _calculateFatPercentage(foodItem),
            ),
            const SizedBox(height: 12),
            NutritionRow(
              label: 'Fiber',
              value: '${foodItem.fiber.toStringAsFixed(1)} g',
              color: Colors.brown,
              percentage: 0.0, // Fiber doesn't contribute to calorie percentage
            ),
          ],
        ),
      ),
    );
  }

  double _calculateProteinPercentage(FoodItem item) {
    final totalCalories = item.calories;
    if (totalCalories == 0) return 0.0;
    final proteinCalories = item.protein * 4; // 4 cal per gram
    return (proteinCalories / totalCalories) * 100;
  }

  double _calculateCarbPercentage(FoodItem item) {
    final totalCalories = item.calories;
    if (totalCalories == 0) return 0.0;
    final carbCalories = item.carbs * 4; // 4 cal per gram
    return (carbCalories / totalCalories) * 100;
  }

  double _calculateFatPercentage(FoodItem item) {
    final totalCalories = item.calories;
    if (totalCalories == 0) return 0.0;
    final fatCalories = item.fat * 9; // 9 cal per gram
    return (fatCalories / totalCalories) * 100;
  }
}

class NutritionRow extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final double percentage;

  const NutritionRow({
    super.key,
    required this.label,
    required this.value,
    required this.color,
    required this.percentage,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(6),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.bodyMedium,
          ),
        ),
        Text(
          value,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        if (percentage > 0) ...[
          const SizedBox(width: 8),
          Text(
            '${percentage.toStringAsFixed(1)}%',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
            ),
          ),
        ],
      ],
    );
  }
}

class MacroDistributionCard extends StatelessWidget {
  final FoodItem foodItem;

  const MacroDistributionCard({super.key, required this.foodItem});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final proteinCals = foodItem.protein * 4;
    final carbCals = foodItem.carbs * 4;
    final fatCals = foodItem.fat * 9;
    final totalMacroCals = proteinCals + carbCals + fatCals;

    if (totalMacroCals == 0) {
      return const SizedBox.shrink();
    }

    final proteinPercent = (proteinCals / totalMacroCals) * 100;
    final carbPercent = (carbCals / totalMacroCals) * 100;
    final fatPercent = (fatCals / totalMacroCals) * 100;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.pie_chart, color: Colors.indigo),
                const SizedBox(width: 8),
                Text(
                  'Macronutrient Distribution',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              height: 20,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: theme.colorScheme.surfaceContainerHighest,
              ),
              child: Row(
                children: [
                  if (proteinPercent > 0)
                    Expanded(
                      flex: proteinPercent.round(),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.blue,
                          borderRadius: BorderRadius.horizontal(
                            left: const Radius.circular(10),
                            right: carbPercent == 0 && fatPercent == 0
                                ? const Radius.circular(10)
                                : Radius.zero,
                          ),
                        ),
                      ),
                    ),
                  if (carbPercent > 0)
                    Expanded(
                      flex: carbPercent.round(),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.green,
                          borderRadius: BorderRadius.horizontal(
                            left: proteinPercent == 0 ? const Radius.circular(10) : Radius.zero,
                            right: fatPercent == 0 ? const Radius.circular(10) : Radius.zero,
                          ),
                        ),
                      ),
                    ),
                  if (fatPercent > 0)
                    Expanded(
                      flex: fatPercent.round(),
                      child: Container(
                        decoration: const BoxDecoration(
                          color: Colors.purple,
                          borderRadius: BorderRadius.horizontal(
                            right: Radius.circular(10),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                MacroLegendItem(
                  color: Colors.blue,
                  label: 'Protein',
                  percentage: proteinPercent,
                ),
                MacroLegendItem(
                  color: Colors.green,
                  label: 'Carbs',
                  percentage: carbPercent,
                ),
                MacroLegendItem(
                  color: Colors.purple,
                  label: 'Fat',
                  percentage: fatPercent,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class MacroLegendItem extends StatelessWidget {
  final Color color;
  final String label;
  final double percentage;

  const MacroLegendItem({
    super.key,
    required this.color,
    required this.label,
    required this.percentage,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          '${percentage.toStringAsFixed(1)}%',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
          ),
        ),
      ],
    );
  }
}