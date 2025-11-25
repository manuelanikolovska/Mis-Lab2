import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/category.dart';
import '../models/meal.dart';
import '../models/meal_detail.dart';

class ApiService {
  static const String baseUrl = 'https://www.themealdb.com/api/json/v1/1';

  final http.Client _client;

  ApiService({http.Client? client}) : _client = client ?? http.Client();

  Future<List<Category>> fetchCategories() async {
    final uri = Uri.parse('$baseUrl/categories.php');
    final response = await _client.get(uri);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final List categoriesJson = data['categories'] as List;
      return categoriesJson
          .map((e) => Category.fromJson(e as Map<String, dynamic>))
          .toList();
    } else {
      throw Exception('Failed to load categories');
    }
  }

  Future<List<Meal>> fetchMealsByCategory(String category) async {
    final uri = Uri.parse('$baseUrl/filter.php?c=$category');
    final response = await _client.get(uri);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final List mealsJson = data['meals'] as List;
      return mealsJson
          .map((e) =>
          Meal.fromFilterJson(e as Map<String, dynamic>, category))
          .toList();
    } else {
      throw Exception('Failed to load meals');
    }
  }

  /// search.php?s={query}
  /// потоа се филтрира по category за да останат само од таа категорија
  Future<List<Meal>> searchMealsInCategory(
      String query, String category) async {
    final uri = Uri.parse('$baseUrl/search.php?s=$query');
    final response = await _client.get(uri);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final List? mealsJson = data['meals'] as List?;
      if (mealsJson == null) {
        return [];
      }
      final allMeals = mealsJson
          .map((e) => Meal.fromSearchJson(e as Map<String, dynamic>))
          .toList();

      return allMeals
          .where((meal) => meal.category == category)
          .toList();
    } else {
      throw Exception('Failed to search meals');
    }
  }

  Future<MealDetail> fetchMealDetail(String id) async {
    final uri = Uri.parse('$baseUrl/lookup.php?i=$id');
    final response = await _client.get(uri);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final List mealsJson = data['meals'] as List;
      final mealJson = mealsJson.first as Map<String, dynamic>;
      return MealDetail.fromJson(mealJson);
    } else {
      throw Exception('Failed to load meal detail');
    }
  }

  Future<MealDetail> fetchRandomMeal() async {
    final uri = Uri.parse('$baseUrl/random.php');
    final response = await _client.get(uri);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final List mealsJson = data['meals'] as List;
      final mealJson = mealsJson.first as Map<String, dynamic>;
      return MealDetail.fromJson(mealJson);
    } else {
      throw Exception('Failed to load random meal');
    }
  }
}
