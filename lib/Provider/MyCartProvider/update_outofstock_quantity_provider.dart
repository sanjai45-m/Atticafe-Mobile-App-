import 'dart:convert';
import 'package:atticafe/UrlConfig/baseurl.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../UrlConfig/jwt.dart';

class DeleteCartProvider with ChangeNotifier {

  bool _isLoading = false;

  bool get isLoading => _isLoading;

  /// Updates the quantity of an item in the cart.
  Future<bool> updateCartQuantity({required int cartId, required int quantity}) async {

    final String url = '${Baseurl.Apiurl}api/AddToCart/UpdateMyCartQuantity/$cartId/$quantity';

    _isLoading = true;
    notifyListeners();
    final headers = await jwtTokenAuthorise.getHeaders();
    try {
      final response = await http.post(
        Uri.parse(url),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
      } else {
        throw Exception("Failed to update cart");
      }
    } catch (error) {
      throw Exception("Error updating cart: $error");
    } finally {
      _isLoading = false;
      notifyListeners();
      return true;
    }
  }
}
