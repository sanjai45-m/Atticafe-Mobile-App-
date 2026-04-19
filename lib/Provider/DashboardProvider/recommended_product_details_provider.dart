import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import '../../CommonMethods/common_methods.dart';
import '../../Model/DashboardModel/bestseller_recommended_productdetails_model.dart';
import '../../UrlConfig/baseurl.dart';
import '../../UrlConfig/jwt.dart';

class GetRecommendedProductsProvider with ChangeNotifier {
  List<GetBestProductDetails> getrecommendedproducts = [];
  bool _isLoading = false;
  bool get isLoading => _isLoading;
  int count = 10;

  Future<void> fetchRecommendedProducts(int storeid,int count) async {
    _isLoading = true;
    notifyListeners();

    final url = '${Baseurl.Apiurl}api/Product/GetRecommendedProductsForStore?storeId=$storeid&top=$count';
    try {
      final headers = await jwtTokenAuthorise.getHeaders();
      final response = await http.get(Uri.parse(url),headers: headers);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

          getrecommendedproducts  = (data['recommendedProducts'] as List<dynamic>? ?? [])
              .map((item) => GetBestProductDetails.fromJson(item))
              .toList();

      } else {
        throw Exception("Something went wrong. Please try again.");
      }
    } catch (e) {
      throw Exception("Could not load recommendations. Please check your connection.");
    }
    _isLoading = false;
    notifyListeners();
  }
}