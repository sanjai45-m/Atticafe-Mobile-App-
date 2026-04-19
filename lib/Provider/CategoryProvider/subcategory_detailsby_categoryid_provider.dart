import 'dart:convert';
import 'package:atticafe/CommonMethods/common_methods.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../Model/CategoryModel/subcategory_model.dart';
import '../../UrlConfig/baseurl.dart';
import '../../UrlConfig/jwt.dart';


class SubCategoryProvider with ChangeNotifier {
  List<GetSubctageorymodel> _subCategories = [];
  bool _isLoading = false;

  List<GetSubctageorymodel> get subCategories => _subCategories;
  bool get isLoading => _isLoading;

  Future<bool> fetchSubCategories(int categoryId) async {
    final url = '${Baseurl.Apiurl}api/SubCategory/GetSubCategoriesByCategoryId/$categoryId';
   bool val =false;
    try {
      _isLoading = true;

      final headers = await jwtTokenAuthorise.getHeaders();
      final response = await http.get(Uri.parse(url),headers:headers );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
          _subCategories = (data['subCategories'] as List)
              .map((subcategory) => GetSubctageorymodel.fromJson(subcategory))
              .toList();
          val = true;
      } else {
        val = false;
      }
    } catch (error) {
      val = false;
      rethrow;
    } finally {

      _isLoading = false;
      notifyListeners();
      return val;
    }
  }
}
