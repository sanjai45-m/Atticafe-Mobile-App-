import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../CommonMethods/common_methods.dart';
import '../../Model/DashboardModel/product_map_model.dart';
import '../../UrlConfig/baseurl.dart';
import '../../UrlConfig/jwt.dart';

class ProductMapApiprovider with ChangeNotifier {
  List<ProductMapModel> _products = [];
  bool _isLoading = false;

  List<ProductMapModel> get products => _products;
  bool get isLoading => _isLoading;

  Future<void> fetchProductsByStoreId(int storeid) async {
    _isLoading = true;
    notifyListeners();
    final url = Uri.parse(Baseurl.Apiurl+'api/Product/GetProductsByStoreId/'+storeid.toString());

    try {
      final headers = await jwtTokenAuthorise.getHeaders();
      final response = await http.get(url,headers: headers);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          final List<dynamic> productsData = data['products'];
          _products = productsData
              .map<ProductMapModel>((productJson) => ProductMapModel.fromJson(productJson))
              .toList();
        } else {
          throw Exception(data['message'] ?? "Failed to fetch products.");
        }
      } else {
        throw Exception("Failed to fetch products. Server returned status ${response.statusCode}.");
      }
    } catch (e) {
      throw Exception("Error fetching products. Please check your connection.");
    }finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}

