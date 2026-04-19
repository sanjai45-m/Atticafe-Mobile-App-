import 'dart:convert';
import 'package:atticafe/UrlConfig/jwt.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart'as http;
import '../../Model/CategoryFiltersModel/category_filters_model.dart';
import '../../UrlConfig/baseurl.dart';

class FilterProvider with ChangeNotifier {

  List<Filter> _filters = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Filter> get filters => _filters;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchFiltersByCategoryId(int categoryId) async {
    final url = Uri.parse('${Baseurl.Apiurl}api/Filter/GetFiltersByCategoryId/$categoryId');

    _isLoading = true;
    _errorMessage = null;
    _filters.clear();
    notifyListeners();

    final headers = await jwtTokenAuthorise.getHeaders();
    try {
      final response = await http.get(url,headers: headers);

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        List<dynamic> filtersData = jsonData['filters'];

        if (filtersData.isEmpty) {
          _filters = [];
        } else {
          _filters = filtersData.map((data) => Filter.fromJson(data)).toList();
        }
      } else {
        throw Exception('Failed to fetch filters');
      }
    } catch (error) {
      _errorMessage = error.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  void clearFilters() {
    _filters = [];
    notifyListeners();
  }
}