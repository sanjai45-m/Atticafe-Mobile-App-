import 'package:atticafe/CommonMethods/common_methods.dart';
import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../Model/CategoryModel/cart_map_model.dart';
import '../../UrlConfig/baseurl.dart';
import '../../UrlConfig/jwt.dart';

class CartProvider with ChangeNotifier {
  CartResponse? cartResponse;
  bool isLoading = false;

  Future<void> fetchCartDetails(int param1, int param2, int param3) async {
    isLoading = true;
    notifyListeners();

    try {
      final headers = await jwtTokenAuthorise.getHeaders();
      final response = await http.get(
        Uri.parse(
          '${Baseurl.Apiurl}api/AddToCart/GetProductDetailListInCart/$param1/$param2/$param3',
        ),
        headers: headers
      );
      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        cartResponse = CartResponse.fromJson(jsonData);
      } else {
        throw Exception('Failed to load cart details');
      }
    } catch (error) {
      rethrow;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
