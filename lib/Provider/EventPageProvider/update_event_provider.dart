import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import '../../Model/EventPageModel/book_upcoming_event_model.dart';
import '../../UrlConfig/baseurl.dart';
import '../../UrlConfig/jwt.dart';

class UpdateEventProvider with ChangeNotifier {
  Future<bool> UpdateEvent(int BookingId,BookUpcomingEventModel updatemodel) async {
    try {
      Uri url = Uri.parse("${Baseurl.Apiurl}api/EventBooking/UpdateCustomerEventBooking/$BookingId");
      String jsonBody = json.encode(updatemodel.toJson());
      final headers = await jwtTokenAuthorise.getHeaders();

      var response = await http.post(
        url,
        body: jsonBody,
        headers: headers,
      );
      if ( response.statusCode == 200) {
        notifyListeners();
        return true;
      } else {

        throw Exception('Failed to update the Event booking');
      }
    } catch (e) {

      throw Exception('An error occurred while updating the Event Booking');
    }
  }
}
