import 'dart:convert';
import 'package:atticafe/UrlConfig/jwt.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../Model/ProductRecustomizationModel/product_recustomization_model.dart';
import '../../UrlConfig/baseurl.dart';

class RecustomProvider with ChangeNotifier {
  // Replace with your API base URL

  Future<bool> createCartProduct(ReCartProductRequest request) async {
    const String url = "${Baseurl.Apiurl}api/Product/UpdateProductByCartProductMapId";
    final headers = await jwtTokenAuthorise.getHeaders();
    try {
      final response = await http.post(
        Uri.parse(url),
        headers:headers,
        body: jsonEncode(request.toJson()),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        notifyListeners();
        return true;
      } else {
        notifyListeners();
        return false;
      }
    } catch (e) {
      notifyListeners();
      return false;
    }
  }
}
