import 'dart:convert';
import 'package:atticafe/Model/CategoryModel/product_size_model.dart';
import 'package:atticafe/UrlConfig/jwt.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../CommonMethods/common_methods.dart';
import '../../UrlConfig/baseurl.dart';
import '../../toasterr/toasterr/toast_service.dart';


class SizeProvider extends ChangeNotifier {
  List<SizeModel> _sizes = [];
  bool _isLoading = false;

  List<SizeModel> get sizes => _sizes;
  bool get isLoading => _isLoading;

  Future<void> fetchSizes(int productId,BuildContext context) async {
    _isLoading = true;
    notifyListeners();
    final headers = await jwtTokenAuthorise.getHeaders();
    final url =
        "${Baseurl.Apiurl}api/Product/GetSizeMapsByProductId/$productId";

    try {
      final response = await http.get(Uri.parse(url),headers: headers);
      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        final SizesResponse sizesResponse = SizesResponse.fromJson(data);
        _sizes = sizesResponse.sizes;
      } else {
        ToastService.showError(context,'Failed to load sizes');
      }
    } catch (error) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
