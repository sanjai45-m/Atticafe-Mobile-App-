import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import '../../CommonMethods/common_methods.dart';
import '../../Model/EventPageModel/book_upcoming_event_model.dart';
import '../../Model/EventPageModel/event_booking_response _model.dart';
import '../../UrlConfig/baseurl.dart';
import '../../UrlConfig/jwt.dart';

class BookUpcomingEventsProvider with ChangeNotifier {
  EventBooking? bookedEventDetails;

  Future<EventBooking?> bookUpcomingEvents(BookUpcomingEventModel enquirymodel) async {
    try {
      Uri url = Uri.parse("${Baseurl.Apiurl}api/EventBooking/CreateEventBooking");
      String jsonBody = json.encode(enquirymodel.toJson());

      final headers = await jwtTokenAuthorise.getHeaders();

      var response = await http.post(
        url,
        body: jsonBody,
        headers: headers,
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        final eventResponse = EventBookingResponseModel.fromJson(responseData);
          final bookingData = eventResponse.eventBooking;
          bookedEventDetails = bookingData;
          notifyListeners();
          return bookingData;
      } else {
        var errorResponse = json.decode(response.body);
        throw Exception(errorResponse['message'] ?? 'Booking failed.');
      }
    } catch (e) {
      throw Exception('An error occurred while booking the upcoming events: ${e.toString()}');
    }
  }
}
