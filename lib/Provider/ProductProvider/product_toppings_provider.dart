import 'dart:convert';
import 'package:atticafe/UrlConfig/jwt.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../Model/CategoryModel/product_toppings_model.dart';
import '../../UrlConfig/baseurl.dart';

/// Model for Topping


/// API Provider for Toppings
class ToppingProvider extends ChangeNotifier {
  List<Topping> _toppings = [];
  bool _isLoading = false;
  String _errorMessage = '';

  List<Topping> get toppings => _toppings;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;

  Future<void> fetchToppings(int productId) async {

    final url = '${Baseurl.Apiurl}api/Product/GetToppingMapsByProductId/$productId';
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      final headers = await jwtTokenAuthorise.getHeaders();
      final response = await http.get(Uri.parse(url),headers: headers);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
          _toppings = (data['tppings'] as List)
              .map((json) => Topping.fromJson(json))
              .toList();

      } else {
        _errorMessage = 'Failed to fetch data. HTTP status: ${response.statusCode}';
      }
    } catch (e) {
      _errorMessage = 'An error occurred: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
