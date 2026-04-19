import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../CommonMethods/common_methods.dart';
import '../../UrlConfig/baseurl.dart';
import '../../UrlConfig/jwt.dart';

class CategoryProvider with ChangeNotifier {
  bool _showAllCategories = false;

  bool get showAllCategories => _showAllCategories;
  bool isLoading = false;
  List<Map<String, dynamic>> categories = [];

  Future<void> fetchCategories(BuildContext context,int storeId) async {
    isLoading = true;
    notifyListeners();
    final url = '${Baseurl.Apiurl}api/Category/GetAllCategoriesIfProductExist?storeId=$storeId';

    try {
      final headers = await jwtTokenAuthorise.getHeaders();
      final response = await http.get(Uri.parse(url),headers: headers);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
          categories = List<Map<String, dynamic>>.from(data['categories']);
      }
      else if(response.statusCode ==401){
        Navigator.pushNamed(context, '/Login');
      }
      else {
        throw Exception('Failed to connect to the server');
      }
    } catch (e) {
      throw Exception('Error fetching categories: $e');
    }

    isLoading = false;
    notifyListeners();
  }
  void toggleShowAllCategories() {
    _showAllCategories = !_showAllCategories;
    notifyListeners();
  }
}
