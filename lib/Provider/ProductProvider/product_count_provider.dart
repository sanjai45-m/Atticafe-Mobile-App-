import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../../CommonMethods/common_methods.dart';
import '../../Model/ProductCountModel/product_count_model.dart';
import '../../UrlConfig/baseurl.dart';
import '../../UrlConfig/jwt.dart';

class ProductCountProvider with ChangeNotifier {
  ProductCount? _productCount;
  bool _isLoading = false;

  ProductCount? get productCount => _productCount;
  bool get isLoading => _isLoading;

  Future<void> fetchProductCount(int id) async {
    String baseUrl = '${Baseurl.Apiurl}api/AddToCart/product-counts';
    final String url = "$baseUrl/$id/${Commonmethod.storeidvalue}";

    _isLoading = true;
    notifyListeners();


    try {
      final headers = await jwtTokenAuthorise.getHeaders();
      final response = await http.get(Uri.parse(url), headers: headers);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        _productCount = ProductCount.fromJson(data);

        notifyListeners();
      } else {
        _productCount = null;
      }
    } catch (error) {
      throw Exception("Error fetching product count: $error");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void cleartext(){
    _productCount=null;
  }
}

// class ProductCountProvider with ChangeNotifier {
//   ProductCount? _productCount;
//   bool _isLoading = false;
//
//   ProductCount? get productCount => _productCount;
//   bool get isLoading => _isLoading;
//
//   Future<void> fetchProductCount(int id) async {
//     _productCount=null;
//      String baseUrl = '${Baseurl.Apiurl}api/AddToCart/product-counts';
//     final String url = "$baseUrl/$id/${Commonmethod.storeidvalue}";
//
//     _isLoading = true;
//     notifyListeners();
//
//     try {
//       final headers = await jwtTokenAuthorise.getHeaders();
//       final response = await http.get(Uri.parse(url),headers: headers);
//
//       if (response.statusCode == 200) {
//         _productCount=null;
//         final data = json.decode(response.body);
//         _productCount = ProductCount.fromJson(data);
//       } else {
//         _productCount=null;
//         // Commonmethod.failuretoaster('Failed to load product counts. Status: ${response.statusCode}');
//       }
//     } catch (error) {
//       debugPrint('Error fetching product counts: $error');
//       rethrow;
//     } finally {
//       _isLoading = false;
//       notifyListeners();
//     }
//   }
//
//   void cleartext(){
//     _productCount=null;
//   }
// }
