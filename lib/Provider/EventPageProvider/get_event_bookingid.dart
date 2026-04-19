import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../Model/EventPageModel/get_event_bookingid_model.dart';
import '../../Model/EventPageModel/upcoming_event_by_eventid_model.dart';
import '../../UrlConfig/baseurl.dart';
import '../../UrlConfig/jwt.dart';

class GetEventBookingid with ChangeNotifier {
  List<GetEventBookingIdModel> geteventbookingid = [];
  bool _isLoading = false;

  bool get isLoading => _isLoading;

  Future<void> getEventBookingId(int customerId) async {
    try {
      _isLoading = true;
      notifyListeners();
      final headers = await jwtTokenAuthorise.getHeaders();
      final url = Uri.parse("${Baseurl.Apiurl}api/EventBooking/GetCustomerEventBookingByCustomerId/$customerId");
      final response = await http.get(url,headers: headers);

      final data = json.decode(response.body);
      if (response.statusCode == 200) {
        final event = GetEventBookingIdModel.fromJson(data['eventBooking']);
        geteventbookingid = [event];
      } else {
        throw Exception('Failed to load Event Booking Details for $customerId');
      }
    } catch (error) {
      throw Exception(
          'An error occurred while fetching Event Booking Details for $customerId.');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}

//
// Future<void> GetUpcomingEventByIdprovider(int eventId,int customerId ) async {
//
//   final SharedPreferences prefs = await SharedPreferences.getInstance();
//   String? CustomerIDS= await prefs.getString('customerID');
//
//   Uri url = Uri.parse(Baseurl.Apiurl +"api/EventDetail/GetAllEvents/$eventId/$customerId");
//
//   try {
//     _isLoading = true;
//     notifyListeners();
//
//     final response = await http.get(url);
//     final data = json.decode(response.body);
//
//     if (data['statusCode'] == 200) {
//       getallupcomingevents = (data['events'] as List)
//           .map((item) => UpcomingEventModel.fromJson(item))
//           .toList();
//     } else {
//       throw Exception('Failed to load Upcoming Event Details');
//     }
//   } catch (error) {
//     print("Error fetching Upcoming Event Details: $error");
//     throw Exception('An error occurred while fetching Upcoming Event details.');
//   } finally {
//     _isLoading = false;
//     notifyListeners();
//   }
// }
