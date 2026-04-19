import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '../../Model/Payment/restore_stock_to_cart.dart';
import '../../UrlConfig/baseurl.dart';
import '../../UrlConfig/jwt.dart';

class RestoreStockProvider with ChangeNotifier {
  bool _isLoading = false;
  bool _isInStock = false;

  bool get isLoading => _isLoading;
  bool get isInStock => _isInStock;

  Future<void> restoreStock(RestoreStockToCart request) async {
    _isLoading = true;
    notifyListeners();

    try {
      final url = Uri.parse('${Baseurl.Apiurl}api/Payment/RestoreStock');
      final headers = await jwtTokenAuthorise.getHeaders();

      final response = await http.post(
        url,
        headers: headers,
        body: json.encode(request.toJson()),
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        _isInStock =true;


        if (kDebugMode) {
          print(' Restore Date Response : $responseData');
        }
      } else {
        throw Exception('Failed to proceed to pay: ${response.statusCode}');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error: $e');
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}