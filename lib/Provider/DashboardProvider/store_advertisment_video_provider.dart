import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../CommonMethods/common_methods.dart';
import '../../Model/DashboardModel/store_advertisment_video_model.dart';
import '../../UrlConfig/baseurl.dart';
import '../../UrlConfig/jwt.dart';

class GetStoreadvertismentvideoprovider with ChangeNotifier {
  List<GetStoreAdvertismentsVideoModels> getstoreadvertismentvideo = [];
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<void> FetchStoreAdvertismentVideo() async {
    _isLoading = true;
    notifyListeners();

      const url = '${Baseurl.Apiurl}api/StoreAdvertisement/GetStoreAdvertisements';
    try {
      final headers = await jwtTokenAuthorise.getHeaders();
      final response = await http.get(Uri.parse(url),headers: headers);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
          getstoreadvertismentvideo = (data['storeAdvertisements'] as List<dynamic>)
              .cast<Map<String, dynamic>>()
              .map((item) => GetStoreAdvertismentsVideoModels.fromJson(item))
              .toList();

      } else {
        throw Exception("Something went wrong. Please try again.");
      }
    } catch (e) {
      throw Exception("Could not load Store Advertisments. Please check your connection.");
    }
    _isLoading = false;
    notifyListeners();
  }
}
