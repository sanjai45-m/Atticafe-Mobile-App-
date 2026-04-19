import 'dart:convert';

import 'package:http/http.dart'as http;
import 'package:flutter/material.dart';

import '../../UrlConfig/baseurl.dart';
import '../../UrlConfig/jwt.dart';

class NonAddToCartProvider with ChangeNotifier {
  bool isLoading = false;
  bool isUpdating = false;
  String? errorMessage;

  Future<void> addNonCustomizableToCart({
    required int customerId,
    required int storeId,
    required int productId,
    required double price,
    required int quantity,
  }) async {
    if (isUpdating) return;

    isUpdating = true;
    notifyListeners();
    final url = "${Baseurl.Apiurl}api/AddToCart/AddNonCustomizableToCart?customerId=$customerId&storeId=$storeId";
    final body = jsonEncode({
      "productId": productId,
      "price": price,
      "quantity": quantity,
    });

    try {
      final headers = await jwtTokenAuthorise.getHeaders();
      isLoading = true;
      notifyListeners();

      final response = await http.post(Uri.parse(url), headers: headers, body: body);

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        errorMessage = responseData["message"];
      } else {
        errorMessage = "Failed to add to NonCustomizable cart. Server error ${response.statusCode}.";
        throw Exception(errorMessage);
      }
    } catch (e) {
      errorMessage = "No Internet Connection. Please try again.";
      throw Exception(errorMessage);
    } finally {
      isUpdating = false;
      isLoading = false;
      notifyListeners();
    }
  }
}

