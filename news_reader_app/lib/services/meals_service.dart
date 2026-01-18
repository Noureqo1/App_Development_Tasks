import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/meal.dart';

class MealsService {
  final String baseUrl = 'https://www.themealdb.com/api/json/v1/1';

  Future<List<Meal>> searchMeals(String query) async {
    final url = '$baseUrl/search.php?s=$query';

    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        // API returns null for meals if no results found
        if (data['meals'] == null) {
          return [];
        }
        
        final List<dynamic> mealsJson = data['meals'];
        return mealsJson.map((json) => Meal.fromJson(json)).toList();
      } else {
        throw Exception('Failed to search meals');
      }
    } catch (e) {
      throw Exception('Error searching meals: $e');
    }
  }
}
