class FoodItem {
  final String id;
  final String name;
  final String imagePath;
  final double calories;
  final double protein;
  final double carbs;
  final double fat;
  final double fiber;
  final String servingSize;
  final DateTime timestamp;

  FoodItem({
    required this.id,
    required this.name,
    required this.imagePath,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.fiber,
    required this.servingSize,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'imagePath': imagePath,
        'calories': calories,
        'protein': protein,
        'carbs': carbs,
        'fat': fat,
        'fiber': fiber,
        'servingSize': servingSize,
        'timestamp': timestamp.toIso8601String(),
      };

  factory FoodItem.fromJson(Map<String, dynamic> json) => FoodItem(
        id: json['id'],
        name: json['name'],
        imagePath: json['imagePath'],
        calories: json['calories'].toDouble(),
        protein: json['protein'].toDouble(),
        carbs: json['carbs'].toDouble(),
        fat: json['fat'].toDouble(),
        fiber: json['fiber'].toDouble(),
        servingSize: json['servingSize'],
        timestamp: DateTime.parse(json['timestamp']),
      );
}

class NutritionSummary {
  final double totalCalories;
  final double totalProtein;
  final double totalCarbs;
  final double totalFat;
  final double totalFiber;
  final int itemsCount;

  NutritionSummary({
    required this.totalCalories,
    required this.totalProtein,
    required this.totalCarbs,
    required this.totalFat,
    required this.totalFiber,
    required this.itemsCount,
  });

  factory NutritionSummary.fromFoodItems(List<FoodItem> items) {
    double calories = 0;
    double protein = 0;
    double carbs = 0;
    double fat = 0;
    double fiber = 0;

    for (var item in items) {
      calories += item.calories;
      protein += item.protein;
      carbs += item.carbs;
      fat += item.fat;
      fiber += item.fiber;
    }

    return NutritionSummary(
      totalCalories: calories,
      totalProtein: protein,
      totalCarbs: carbs,
      totalFat: fat,
      totalFiber: fiber,
      itemsCount: items.length,
    );
  }
}