import 'dart:convert';
import 'package:http/http.dart' as http;
import '../auth_util.dart';

class ApiService {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
  );

  static Future<http.Response> testConnection() async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/hello'),
    );
    return response;
  }

  static Future<http.Response> login(
    String email,
    String password,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/auth/login'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );

    return response;
  }

  static Future<http.Response> register({
  required String firstName,
  required String lastName,
  required String email,
  required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/auth/register'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'firstName': firstName,
        'lastName': lastName,
        'email': email,
        'password': password,
      }),
    );

    return response;
  }

  static Future<http.Response> getPantry() async {
    final token = currentUserToken;

    if (token == null || token.isEmpty) {
      throw Exception('User is not authenticated');
    }

    final response = await http.get(
      Uri.parse('$baseUrl/api/pantry'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
   );

  return response;
  }

  static Future<http.Response> addPantryItem({
    int? productId,
    required String foodName,
    required double quantity,
    required String unit,
    String? expirationDate,
  }) async {
    final token = currentUserToken;

    if (token == null || token.isEmpty) {
      throw Exception('User is not authenticated');
    }

    final response = await http.post(
      Uri.parse('$baseUrl/api/pantry/items'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'productId': productId,
        'foodName': foodName,
        'quantity': quantity,
        'unit': unit,
        'expirationDate': expirationDate,
      }),
    );

    return response;
  }

  static Future<http.Response> updatePantryItem({
    required int itemId,
    int? productId,
    required String foodName,
    required double quantity,
    required String unit,
    String? expirationDate,
    }) async {
    final token = currentUserToken;

    if (token == null || token.isEmpty) {
      throw Exception('User is not authenticated');
    }

    final response = await http.put(
      Uri.parse('$baseUrl/api/pantry/items/$itemId'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'productId': productId,
        'foodName': foodName,
        'quantity': quantity,
        'unit': unit,
        'expirationDate': expirationDate,
      }),
    );

    return response;
  }

  static Future<http.Response> deletePantryItem(int itemId) async {
    final token = currentUserToken;

    if (token == null || token.isEmpty) {
      throw Exception('User is not authenticated');
    }

    final response = await http.delete(
      Uri.parse('$baseUrl/api/pantry/items/$itemId'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    return response;
  }

  static Future<http.Response> lookupProduct(String barcode) async {
    final token = currentUserToken;

    if (token == null || token.isEmpty) {
      throw Exception('User is not authenticated');
    }

    final response = await http.get(
      Uri.parse('$baseUrl/api/products/$barcode'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    return response;
  }

}