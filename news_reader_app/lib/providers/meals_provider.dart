import 'package:flutter/material.dart';
import '../models/meal.dart';
import '../services/meals_service.dart';

class MealsProvider with ChangeNotifier {
  final MealsService _service = MealsService();
  
  bool isLoading = false;
  List<Meal> meals = [];
  String? errorMessage;

  Future<void> searchMeals(String query) async {
    if (query.trim().isEmpty) {
      meals = [];
      notifyListeners();
      return;
    }

    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      meals = await _service.searchMeals(query);
      isLoading = false;
    } catch (e) {
      errorMessage = e.toString();
      isLoading = false;
      meals = [];
    }

    notifyListeners();
  }

  void clearSearch() {
    meals = [];
    errorMessage = null;
    notifyListeners();
  }
}
