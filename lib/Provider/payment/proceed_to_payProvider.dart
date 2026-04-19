import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '../../Model/Payment/proceed_to_pay.dart';
import '../../UrlConfig/baseurl.dart';
import '../../UrlConfig/jwt.dart';

class ProceedToPayProvider with ChangeNotifier {
  bool _isLoading = false;
  bool _isInStock = false;
  String _errorMessage = '';

  bool get isLoading => _isLoading;
  bool get isInStock => _isInStock;
  String get errorMessage => _errorMessage;

  Future<void> proceedToPay(ProceedToPayRequest request) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      final url = Uri.parse('${Baseurl.Apiurl}api/Payment/ProceedToPay');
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
          print(responseData);
        }
      } else {
        final errorData = json.decode(response.body);
        print("error :$errorData");
        _isInStock = false;
        _errorMessage = errorData['errorMessage'] ?? 'Something went wrong';
      }
    }catch (e) {
      _isInStock = false;
      if (_errorMessage.isEmpty) {
        _errorMessage = 'Something went wrong. Please try again.';
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}