import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../CommonMethods/common_methods.dart';
import '../../Model/CategoryModel/subcategory_model.dart';
import '../../UrlConfig/baseurl.dart';
import '../../UrlConfig/jwt.dart';

class SubCategoryProvider with ChangeNotifier {
  bool isLoading = false;
  List<GetSubctageorymodel> subcategories = [];

  Future<void> fetchSubCategories() async {
    isLoading = true;
    notifyListeners();

    const url = '${Baseurl.Apiurl}api/SubCategory/GetAllSubCategories';
    try {
      final headers = await jwtTokenAuthorise.getHeaders();
      final response = await http.get(Uri.parse(url),headers: headers);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
          subcategories = (data['subCategories'] as List)
              .map((item) => GetSubctageorymodel.fromJson(item))
              .toList();
      } else {
       throw Exception('Failed to connect to the server');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }

    isLoading = false;
    notifyListeners();
  }
}