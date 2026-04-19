
import 'dart:convert';
import 'package:atticafe/CommonMethods/common_methods.dart';
import 'package:atticafe/UrlConfig/baseurl.dart';
import 'package:atticafe/UrlConfig/jwt.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart'as http;
import '../../Model/CategoryModel/cart_post_model.dart';

class AddToCartProvider with ChangeNotifier {
  bool isLoading = false;
  String? errorMessage;
  dynamic response;

  Future<bool> addToCart(int customerId, int storeId, AddToCartRequest request) async {

    final String url = "${Baseurl.Apiurl}api/AddToCart/AddToCart?customerId=$customerId&storeId=$storeId";
    isLoading = true;
    errorMessage = null;
    notifyListeners();
     bool value= false;

    try {
      final headers = await jwtTokenAuthorise.getHeaders();
      final response = await http.post(
        Uri.parse(url),
        headers:headers,
        body: jsonEncode(request.toJson()),
      );

      if (response.statusCode == 200) {
        value = true;
        this.response = jsonDecode(response.body);
        errorMessage = null;
        return value;
      } else {
        errorMessage = "Error: ${response.statusCode}, ${response.reasonPhrase}";
        return value;
      }
    } catch (e) {
      errorMessage = "Exception occurred: $e";
      return value;
    } finally {

      isLoading = false;
      notifyListeners();
      return value;
    }
  }
}
