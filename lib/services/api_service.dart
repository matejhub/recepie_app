import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/meal.dart';
import '../models/meal_category.dart';
import '../models/meal_summary.dart';

class ApiService {
  static const String _host = 'www.themealdb.com';
  static const String _base = '/api/json/v1/1';

  static Future<Map<String, dynamic>> _get(
      String path, {
        Map<String, String>? query,
      }) async {
    final uri = Uri.https(_host, '$_base/$path', query);
    final response = await http.get(uri);
    if (response.statusCode != 200) {
      throw Exception('Server error: ${response.statusCode}');
    }
    return json.decode(response.body) as Map<String, dynamic>;
  }


  static Future<List<MealCategory>> fetchCategories() async {
    final data = await _get('categories.php');
    final list = (data['categories'] as List?) ?? [];
    return list
        .map((e) => MealCategory.fromJson(e as Map<String, dynamic>))
        .toList();
  }


  static Future<List<MealSummary>> fetchMealsByCategory(
      String category) async {
    final data = await _get('filter.php', query: {'c': category});
    final list = (data['meals'] as List?) ?? [];
    return list
        .map((e) => MealSummary.fromJson(e as Map<String, dynamic>))
        .toList();
  }


  static Future<List<MealSummary>> searchMealsInCategory({
    required String query,
    required String category,
  }) async {
    final data = await _get('search.php', query: {'s': query});
    final list = (data['meals'] as List?) ?? [];
    return list
        .where((e) => e['strCategory'] == category)
        .map((e) => MealSummary.fromJson(e as Map<String, dynamic>))
        .toList();
  }


  static Future<Meal> fetchMealDetail(String id) async {
    final data = await _get('lookup.php', query: {'i': id});
    final list = (data['meals'] as List?) ?? [];
    if (list.isEmpty) throw Exception('Recipe not found');
    return Meal.fromJson(list.first as Map<String, dynamic>);
  }


  static Future<Meal> fetchRandomMeal() async {
    final data = await _get('random.php');
    final list = (data['meals'] as List?) ?? [];
    if (list.isEmpty) throw Exception('No recipe returned');
    return Meal.fromJson(list.first as Map<String, dynamic>);
  }
}