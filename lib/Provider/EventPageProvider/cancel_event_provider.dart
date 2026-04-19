import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import '../../CommonMethods/common_methods.dart';
import '../../Model/EventPageModel/cancel_event_model.dart';
import '../../Model/FranchiseEnquiryModel/franchise_enquiry_model.dart';
import '../../UrlConfig/baseurl.dart';
import '../../UrlConfig/jwt.dart';

class CancelEventProvider with ChangeNotifier {

  Future<bool> CancelEvent(int BookingId,CancelEventModel cancelmodel) async {
    try {
      Uri url = Uri.parse("${Baseurl.Apiurl}api/EventBooking/CancelEvent/$BookingId");
      String jsonBody = json.encode(cancelmodel.toJson());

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
       return false;
      }
    } catch (e) {
      return false;
    }
  }
}
