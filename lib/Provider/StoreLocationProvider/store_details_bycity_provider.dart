import 'package:atticafe/UrlConfig/baseurl.dart';
import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../Model/SelectStoreModel/select_store_model.dart';
import '../../UrlConfig/jwt.dart';


class StoreProviderBycity with ChangeNotifier {
  bool isLoading = false;
  List<Store> stores = [];

  Future<void> fetchStoresByCity(int locationid) async {
    isLoading = true;
    notifyListeners();
    final headers = await jwtTokenAuthorise.getHeaders();
    final url = Uri.parse("${Baseurl.Apiurl}api/Store/GetStoreByLocationId/$locationid");

    try {
      final response = await http.get(url,headers: headers);
      final data = json.decode(response.body);
      if (response.statusCode == 200) {
        stores = (data['stores'] as List).map((store) => Store.fromJson(store)).toList();
      } else {
        throw Exception(data['message']??'Failed to load fetching Stores By City');
      }
    } catch (error) {
      throw Exception('An error occurred while fetching Stores By City details.');
    }

    isLoading = false;
    notifyListeners();
  }
}
