import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../Model/EventPageModel/get_gst_details_model.dart';
import '../../UrlConfig/baseurl.dart';
import '../../UrlConfig/jwt.dart';

class GetGstProvider with ChangeNotifier {
  List<GetGstDetailsModel> getallgst= [];
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<void> fetchGstDetails() async {
    const url = "${Baseurl.Apiurl}api/Gst/GetAllGst";
    try {
      _isLoading = true;
      notifyListeners();
      final headers = await jwtTokenAuthorise.getHeaders();
      final response = await http.get(Uri.parse(url),headers: headers);
      final data = json.decode(response.body);
      if (response.statusCode == 200) {
        getallgst = (data['gst'] as List)
            .map((item) => GetGstDetailsModel.fromJson(item))
            .toList();
      } else {
        throw Exception(data['message']??'Failed to load Gst Details');
      }
    } catch (error) {
      throw Exception('An error occurred while fetching Gst Details');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}