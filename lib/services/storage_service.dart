import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nourisheye/models/food_item.dart';

class StorageService {
  static const String _foodItemsKey = 'food_items';

  static Future<List<FoodItem>> getFoodItems() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_foodItemsKey);
      
      if (jsonString == null) return [];
      
      final List<dynamic> jsonList = jsonDecode(jsonString);
      return jsonList.map((json) => FoodItem.fromJson(json)).toList();
    } catch (e) {
      print('Error loading food items: $e');
      return [];
    }
  }

  static Future<void> saveFoodItem(FoodItem foodItem) async {
    try {
      final items = await getFoodItems();
      items.insert(0, foodItem); // Add to beginning for chronological order
      
      final prefs = await SharedPreferences.getInstance();
      final jsonString = jsonEncode(items.map((item) => item.toJson()).toList());
      await prefs.setString(_foodItemsKey, jsonString);
    } catch (e) {
      print('Error saving food item: $e');
    }
  }

  static Future<void> deleteFoodItem(String id) async {
    try {
      final items = await getFoodItems();
      items.removeWhere((item) => item.id == id);
      
      final prefs = await SharedPreferences.getInstance();
      final jsonString = jsonEncode(items.map((item) => item.toJson()).toList());
      await prefs.setString(_foodItemsKey, jsonString);
    } catch (e) {
      print('Error deleting food item: $e');
    }
  }

  static Future<List<FoodItem>> getTodaysFoodItems() async {
    final items = await getFoodItems();
    final today = DateTime.now();
    
    return items.where((item) {
      return item.timestamp.year == today.year &&
             item.timestamp.month == today.month &&
             item.timestamp.day == today.day;
    }).toList();
  }

  static Future<void> clearAllData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_foodItemsKey);
    } catch (e) {
      print('Error clearing data: $e');
    }
  }
}