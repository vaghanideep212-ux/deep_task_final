import 'dart:convert';
import 'package:http/http.dart' as http;
import '../model/category_model.dart';
import '../model/product_model.dart';

class ApiService {
  static const String _baseUrl = 'https://api.escuelajs.co/api/v1';

  Future<List<CategoryModel>> getCategories() async {
    final response = await http.get(Uri.parse('$_baseUrl/categories'));
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((e) => CategoryModel.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load categories');
    }
  }

  Future<List<ProductModel>> getProducts({int limit = 10, int offset = 0}) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/products?limit=$limit&offset=$offset'),
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((e) => ProductModel.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load products');
    }
  }

  Future<List<ProductModel>> getProductsByCategory(int categoryId) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/categories/$categoryId/products'),
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((e) => ProductModel.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load products for category');
    }
  }

  Future<ProductModel> getProductById(int id) async {
    final response = await http.get(Uri.parse('$_baseUrl/products/$id'));
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return ProductModel.fromJson(data);
    } else {
      throw Exception('Failed to load product');
    }
  }
}
