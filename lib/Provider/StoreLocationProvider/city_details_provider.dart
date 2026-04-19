import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../Model/SelectStoreModel/select_city_model.dart';
import '../../UrlConfig/baseurl.dart';
import '../../UrlConfig/jwt.dart';


class Getallcityloactionprovider with ChangeNotifier {
  List<SelectCityModels> getallcitylocation = [];
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<void> FetchAllCityLoaction() async {
    const url = "${Baseurl.Apiurl}api/Location/GetAllLocations";
    try {
      _isLoading = true;
      notifyListeners();
      final headers = await jwtTokenAuthorise.getHeaders();
      final response = await http.get(Uri.parse(url),headers: headers);
      final data = json.decode(response.body);
      if (response.statusCode == 200) {
        getallcitylocation = (data['locations'] as List)
            .map((item) => SelectCityModels.fromJson(item))
            .toList();
      } else {
        throw Exception(data['message']??'Failed to load Cities');
      }
    } catch (error) {
      throw Exception('An error occurred while fetching City details.');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}