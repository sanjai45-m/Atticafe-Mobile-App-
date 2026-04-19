import 'dart:convert';
import 'package:atticafe/UrlConfig/baseurl.dart';
import 'package:flutter/material.dart';
import '../../CommonMethods/common_methods.dart';
import 'package:http/http.dart'as http;

import '../../Model/CategoryModel/product_model.dart';
import '../../UrlConfig/jwt.dart';
import '../../toasterr/toasterr/toast_service.dart';

class SubProductProvider with ChangeNotifier {
  List<Product> _products = [];
  bool _isLoading = false;

  List<Product> get products => _products;
  bool get isLoading => _isLoading;

  Future<void> fetchProductsByCategoryId(int subcategory,BuildContext context) async {
    _isLoading = true;
    notifyListeners();

    final url = Uri.parse(
        '${Baseurl.Apiurl}api/Product/GetProductsBySubCategoryId/$subcategory');
    try {
      final headers = await jwtTokenAuthorise.getHeaders();
      final response = await http.get(url,headers: headers);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
          final List<dynamic> productsData = data['products'];
          _products = productsData
              .map<Product>((productJson) => Product.fromJson(productJson))
              .toList();
      } else {
        ToastService.showError(context,'Failed to fetch products');
      }
    } catch (e) {
      throw Exception('Error fetching products: $e');
    }

    _isLoading = false;
    notifyListeners();
  }
}
