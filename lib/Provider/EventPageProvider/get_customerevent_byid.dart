import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../Model/EventPageModel/get_created_events_model.dart';
import '../../Model/EventPageModel/get_event_bookingid_model.dart';
import '../../Model/EventPageModel/upcoming_event_by_eventid_model.dart';
import '../../UrlConfig/baseurl.dart';
import '../../UrlConfig/jwt.dart';

class GetCustomereventByid with ChangeNotifier {
  List<CreatedEventsModel> getcustomereventbyid = [];
  bool _isLoading = false;

  bool get isLoading => _isLoading;

  Future<void> getCustomerEventById(int customerEventId) async {
    try {
      _isLoading = true;
      notifyListeners();
      final headers = await jwtTokenAuthorise.getHeaders();
      final url = Uri.parse("${Baseurl.Apiurl}api/CustomerEvent/GetCustomerEventById/$customerEventId");
      final response = await http.get(url,headers: headers);

      final data = json.decode(response.body);
      if (response.statusCode == 200) {
        final event = CreatedEventsModel.fromJson(data['data']);
        getcustomereventbyid = [event];
      } else {
        throw Exception('Failed to load Customer Event Booking Details');
      }
    } catch (error) {
      throw Exception(
          'An error occurred while fetching Customer Event Booking Details.');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}

