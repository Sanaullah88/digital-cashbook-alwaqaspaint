import 'dart:convert';
import 'package:digitalcashbook/core/constants/api_constants.dart';
import 'package:digitalcashbook/data/models/manage_categories_model.dart';
import 'package:http/http.dart' as http;

class CategoryService {
  Future<List<Category>> getCategories() async {
    try {
      final response =
          await http.get(Uri.parse(ApiConstants.getCategoriesUrl()));
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => Category.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load categories: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching categories: $e');
    }
  }

  Future<Category> addCategory(String name, String description) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConstants.getCategoriesUrl()),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': name,
          'description': description,
        }),
      );
      if (response.statusCode == 201) {
        return Category.fromJson(jsonDecode(response.body));
      } else {
        throw Exception('Failed to add category: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error adding category: $e');
    }
  }

  Future<Category> updateCategory(
      String id, String name, String description) async {
    try {
      final response = await http.put(
        Uri.parse(ApiConstants.getCategoryByIdUrl(id)),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': name,
          'description': description,
        }),
      );
      if (response.statusCode == 200) {
        return Category.fromJson(jsonDecode(response.body));
      } else {
        throw Exception('Failed to update category: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error updating category: $e');
    }
  }

  Future<void> deleteCategory(String id) async {
    try {
      final response = await http.delete(
        Uri.parse(ApiConstants.getCategoryByIdUrl(id)),
        headers: {'Content-Type': 'application/json'},
      );
      if (response.statusCode != 200) {
        throw Exception('Failed to delete category: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error deleting category: $e');
    }
  }
}
