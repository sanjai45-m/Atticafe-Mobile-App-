import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../Model/DigitalMarketingModel/getall_digitalmarketing_model.dart';
import '../../Model/EventPageModel/get_created_events_model.dart';
import '../../Model/EventPageModel/get_event_bookingid_model.dart';
import '../../Model/EventPageModel/upcoming_event_by_eventid_model.dart';
import '../../UrlConfig/baseurl.dart';
import '../../UrlConfig/jwt.dart';

class GetDigitalmarketingByid with ChangeNotifier {
  List<GetDigitalMarketingModel> getdigitalmarketingbyid = [];
  bool _isLoading = false;

  bool get isLoading => _isLoading;

  Future<void> getDigitalmarketingById(int marketingid) async {
    try {
      _isLoading = true;
      notifyListeners();
      final headers = await jwtTokenAuthorise.getHeaders();
      final url = Uri.parse("${Baseurl.Apiurl}api/DigitalMarketing/GetDigitalMarketingById/$marketingid");
      final response = await http.get(url,headers: headers);

      final data = json.decode(response.body);
      if (response.statusCode == 200) {
        final dm = GetDigitalMarketingModel.fromJson(data['data']);
        getdigitalmarketingbyid = [dm];
      } else {
        throw Exception('Failed to load Digital Marketing Details');
      }
    } catch (error) {
      throw Exception(
          'An error occurred while fetching Digital Marketing Details.');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}