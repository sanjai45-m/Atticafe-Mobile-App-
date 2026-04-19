import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../Model/EventPageModel/get_booked_slots_model.dart';
import '../../Model/EventPageModel/upcoming_event_by_eventid_model.dart';
import '../../UrlConfig/baseurl.dart';
import '../../UrlConfig/jwt.dart';

class GetBookedSlotsProvider with ChangeNotifier {
  List<GetBookedSlots> getbookingslots = [];
  bool _isLoading = false;

  bool get isLoading => _isLoading;

  Future<void> getBookedSlotsByDate(String date,int storeid) async {
    try {
      _isLoading = true;
      notifyListeners();
      final headers = await jwtTokenAuthorise.getHeaders();
      final url = Uri.parse("${Baseurl.Apiurl}api/CustomerEvent/GetAllBookedSlots/$date/$storeid");
      final response = await http.get(url,headers: headers);

      final data = json.decode(response.body);
      if (response.statusCode == 200) {
        final List<dynamic> slotsJson = data['bookedslots'];
        getbookingslots = slotsJson.map((json) => GetBookedSlots.fromJson(json)).toList();
      } else {
        throw Exception('Failed to get Booked slot Details');
      }
    } catch (error) {
      throw Exception(
          'An error occurred while fetching Booked slot details');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}

