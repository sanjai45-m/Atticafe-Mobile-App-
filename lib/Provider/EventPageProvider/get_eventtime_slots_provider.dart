import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../Model/EventPageModel/get_eventtime_slots_model.dart';
import '../../UrlConfig/baseurl.dart';
import '../../UrlConfig/jwt.dart';


class GetEventtimeSlotsProvider with ChangeNotifier {
  List<GetEventTimeSlotsModel> getalleventtimeslots = [];
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<void> fetchEventTimeSlots() async {
    const url = "${Baseurl.Apiurl}api/EventSlots/GetAllSlots";
    try {
      _isLoading = true;
      notifyListeners();
      final headers = await jwtTokenAuthorise.getHeaders();
      final response = await http.get(Uri.parse(url),headers: headers);
      final data = json.decode(response.body);
      if (response.statusCode == 200) {
        getalleventtimeslots = (data['slots'] as List)
            .map((item) => GetEventTimeSlotsModel.fromJson(item))
            .toList();
      } else {
        throw Exception(data['message']??'Failed to load Event Time Slots');
      }
    } catch (error) {
      throw Exception('An error occurred while fetching Event Time Slots');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}