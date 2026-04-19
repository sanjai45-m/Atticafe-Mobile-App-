import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../CommonMethods/common_methods.dart';
import '../../Model/DashboardModel/product_advertisment_video_model.dart';
import '../../UrlConfig/baseurl.dart';
import '../../UrlConfig/jwt.dart';

class GetProductadvertismentvideoprovider with ChangeNotifier {
  List<GetProductAdvertismentsVideoModels> getproductadvertismentvideo = [];
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<void> FetchProductAdvertismentVideo() async {
    _isLoading = true;
    notifyListeners();

    const url = '${Baseurl.Apiurl}api/ProductAdvertisement/GetProductAdvertisements';
    try {
      final headers = await jwtTokenAuthorise.getHeaders();
      final response = await http.get(Uri.parse(url),headers: headers);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

          final advertisements = data['productAdvertisement'] as List<dynamic>? ?? [];
          getproductadvertismentvideo = advertisements
              .cast<Map<String, dynamic>>()
              .map((item) => GetProductAdvertismentsVideoModels.fromJson(item))
              .toList();
      } else {
        throw Exception( "Failed to fetch product advertisements.");
      }
    } catch (e) {
      throw Exception("An error occurred while fetching product advertisements.");

    }finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
