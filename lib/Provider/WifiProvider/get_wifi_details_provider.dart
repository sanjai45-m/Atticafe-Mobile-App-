import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../UrlConfig/baseurl.dart';
import '../../UrlConfig/jwt.dart';

class GetWifiDetailsProvider with ChangeNotifier {
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<String> getWifiDetails(int storeId,int customerId) async {
    try {
      _isLoading = true;
      notifyListeners();

      final headers = await jwtTokenAuthorise.getHeaders();
      final url = Uri.parse("${Baseurl.Apiurl}api/WifiDetails/GetWifiDetils/$storeId/$customerId");
      final response = await http.get(url,headers: headers);
      final data = jsonDecode(response.body);
      if (response.statusCode == 200) {
        return data['message'];
      } else {
        return data['message'] ?? 'Failed to fetch wifi details';
      }
    } catch (error) {
      return 'Failed to fetch wifi details. Please try again later.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}

