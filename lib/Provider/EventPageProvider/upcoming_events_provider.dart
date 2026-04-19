import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../Model/EventPageModel/upcoming_event_by_eventid_model.dart';
import '../../Model/EventPageModel/upcoming_events_model.dart';
import '../../UrlConfig/baseurl.dart';
import '../../UrlConfig/jwt.dart';

class GetAllUpcomingEventsprovider with ChangeNotifier {
  List<UpcomingEventModel> getallupcomingevents = [];
  bool _isLoading = false;
  bool get isLoading => _isLoading;


  Future<void> FetchMyUpcomingEventsDetails(int customerId) async {
    try {
      _isLoading = true;
      notifyListeners();
      final headers = await jwtTokenAuthorise.getHeaders();
      final url = Uri.parse("${Baseurl.Apiurl}api/EventDetail/GetAllEventsByCustomerId/$customerId");
      final response = await http.get(url, headers: headers);
      final data = json.decode(response.body);

      if (response.statusCode == 200) {
        getallupcomingevents = (data['events'] as List)
            .map((item) => UpcomingEventModel.fromJson(item))
            .toList();
        notifyListeners();
      } else {
        throw Exception('Failed to load Upcoming Event Details');
      }
    } catch (error) {
      throw Exception(
          'An error occurred while fetching Upcoming Event details.');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}

// class GetAllUpcomingEventsprovider with ChangeNotifier {
//   List<UpcomingEventModel> getallupcomingevents = [];
//   bool _isLoading = false;
//
//   bool get isLoading => _isLoading;
//
//   List<dynamic> banners = [];
//
//   Future<void> FetchMyUpcomingEventsDetails() async {
//     print('=======================enter event api');
//     try {
//       _isLoading = true;
//       notifyListeners();
//       final headers = await jwtTokenAuthorise.getHeaders();
//       final url = Uri.parse("${Baseurl.Apiurl}api/EventDetail/GetAllEvents");
//       final response = await http.get(url, headers: headers);
//       final data = json.decode(response.body);
//       if (data['statusCode'] == 200) {
//         getallupcomingevents = (data['events'] as List)
//             .map((item) => UpcomingEventModel.fromJson(item))
//             .toList();
//
//         // _banners.addAll(getallupcomingevents[i].image);
//         banners.clear();
//         banners = getallupcomingevents.map((event) => event.image).toList();
//         print('banner list $banners');
//         notifyListeners();
//       } else {
//         throw Exception('Failed to load Upcoming Event Details');
//       }
//     } catch (error) {
//       print("Error fetching Upcoming Event Details: $error");
//       throw Exception(
//           'An error occurred while fetching Upcoming Event details.');
//     } finally {
//       _isLoading = false;
//       notifyListeners();
//     }
//   }
// }
