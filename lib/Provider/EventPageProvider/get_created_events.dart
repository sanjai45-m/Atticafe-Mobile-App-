import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../Model/EventPageModel/get_created_events_model.dart';
import '../../Model/EventPageModel/upcoming_event_by_eventid_model.dart';
import '../../Model/EventPageModel/upcoming_events_model.dart';
import '../../UrlConfig/baseurl.dart';
import '../../UrlConfig/jwt.dart';

class GetCreatedEvents with ChangeNotifier {
  List<CreatedEventsModel> getallcreatedevents = [];
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<void> fetchCreatedEventsDetails(int customerId) async {
    try {
      _isLoading = true;
      notifyListeners();
      final headers = await jwtTokenAuthorise.getHeaders();

      final url = Uri.parse("${Baseurl.Apiurl}api/CustomerEvent/GetCustomerEventByCustomerId/$customerId");
      final response = await http.get(url, headers: headers);
      final data = json.decode(response.body);
      if (response.statusCode == 200) {
        getallcreatedevents = (data['customerEvents'] as List)
            .map((item) => CreatedEventsModel.fromJson(item))
            .toList();
        notifyListeners();
      } else {
        throw Exception('Failed to load Created Event Details');
      }
    } catch (error) {
      throw Exception('An error occurred while fetching Created Event details.');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
