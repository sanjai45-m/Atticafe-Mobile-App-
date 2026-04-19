import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../CommonMethods/common_methods.dart';
import '../../Model/CategoryModel/cart_map_model.dart';
import '../../UrlConfig/baseurl.dart';
import '../../UrlConfig/jwt.dart';
import '../../toasterr/toasterr/toast_service.dart';

class GetUserRecTypeProductsProvider with ChangeNotifier {
  List<Product> getuserrectypeproducts = [];
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<void> FetchProductsByUserRecType(BuildContext context) async {
    _isLoading = true;
    notifyListeners();

    const url = '${Baseurl.Apiurl}api/Product/GetAllProducts';
    try {
      final headers = await jwtTokenAuthorise.getHeaders();
      final response = await http.get(Uri.parse(url),headers: headers);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

          getuserrectypeproducts = (data['products'] as List<dynamic>)
              .cast<Map<String, dynamic>>()
              .map((item) => Product.fromJson(item))
              .toList();
      } else {
        ToastService.showError(context,'Failed to connect to the server');
      }
    } catch (e) {
      ToastService.showError(context,'An error occurred while fetching  user Recommended or bestseller Type Products');

    }
    _isLoading = false;
    notifyListeners();
  }
}
