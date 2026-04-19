import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import '../../CommonMethods/common_methods.dart';
import '../../Model/DashboardModel/bestseller_recommended_productdetails_model.dart';
import '../../UrlConfig/baseurl.dart';
import '../../UrlConfig/jwt.dart';

class GetBestsellingProductsProvider with ChangeNotifier {
  List<GetBestProductDetails> getbestsellingproducts = [];
  bool _isLoading = false;
  bool get isLoading => _isLoading;
  int count = 10;

  Future<void> fetchBestsellingProducts(int storeid,int count) async {
    _isLoading = true;
    notifyListeners();
    final url = '${Baseurl
        .Apiurl}api/Product/GetBestSellingProducts?storeId=$storeid&top=$count';

    try {
      final headers = await jwtTokenAuthorise.getHeaders();
      final response = await http.get(Uri.parse(url), headers: headers);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
          getbestsellingproducts = (data['products'] as List<dynamic>? ?? [])
              .map((item) => GetBestProductDetails.fromJson(item))
              .toList();
      } else {
        throw Exception("Something went wrong. Please try again.");
      }
    } catch (e) {
      throw Exception(
          "An error occurred while fetching best-selling products.");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}