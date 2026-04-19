import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../Model/CategoryModel/update_cart_request_model.dart';
import '../../UrlConfig/baseurl.dart';
import '../../UrlConfig/jwt.dart';

class Updaterecustomisation with ChangeNotifier {
  Future<bool> updateCart(UpdateCartRequest request, int customerId, int storeId) async {
    final headers = await jwtTokenAuthorise.getHeaders();
    final url =
        "${Baseurl.Apiurl}api/AddToCart/UpdateCart?customerId=$customerId&storeid=$storeId";

    try {
      final response = await http.post(
        Uri.parse(url),
        headers:headers,
        body: jsonEncode(request.toJson()),
      );

      if (response.statusCode == 200) {
        // Handle success response if needed
        notifyListeners();
        return true;
      } else {
        return false;
      }
    } catch (error) {
      return false;
    }
  }
}
