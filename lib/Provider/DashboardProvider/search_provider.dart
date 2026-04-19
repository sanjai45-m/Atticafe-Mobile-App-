import 'dart:convert';
import 'package:http/http.dart' as http;

import 'package:flutter/cupertino.dart';
import '../../CommonMethods/common_methods.dart';
import '../../Model/SearchProductModel/search_product_model.dart';
import '../../UrlConfig/baseurl.dart';
import '../../UrlConfig/jwt.dart';

class SearchProvider with ChangeNotifier {
  SearchModel searchData = SearchModel();
  List<Products>? productList = [];
  bool isLoading = false;

  Future<String> SearchData(
    String searchText,
    String pageNo,
  ) async {
    isLoading = true;
    notifyListeners();

    final headers = await jwtTokenAuthorise.getHeaders();
    final url = Uri.parse("${Baseurl.Apiurl}api/Product/GetAllSearchedProducts?storeId=${Commonmethod.storeidvalue}&pageNumber=$pageNo&pageSize=10&search=$searchText");

    try {
      final response = await http.get(url, headers: headers);
      final searchDecodData = json.decode(response.body);
      if (response.statusCode == 200) {
        searchData = SearchModelData(searchDecodData);

        if (productList == null || searchData.pageNumber == 1) {
          productList = searchData.products ?? [];
          notifyListeners();
        } else {
          productList?.addAll(searchData.products ?? []);
          notifyListeners();
        }
        isLoading = false;
        notifyListeners();
      } else {}
    } catch (error) {
      throw Exception('Error: $error');
    }
    isLoading = false;
    notifyListeners();
    return 'value';
  }
}
