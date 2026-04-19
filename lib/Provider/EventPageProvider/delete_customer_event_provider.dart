import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import '../../Model/EventPageModel/cancel_event_model.dart';
import '../../UrlConfig/baseurl.dart';
import '../../UrlConfig/jwt.dart';

class DeleteCustomerEventProvider with ChangeNotifier {
  Future<bool> DeleteEvent(int customerEventId,CancelEventModel cancelmodel) async {
    try {
      Uri url = Uri.parse("${Baseurl.Apiurl}api/CustomerEvent/DeleteCustomerEvent/$customerEventId");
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
        throw Exception('Failed to cancel the Customer Event booking');
      }
    } catch (e) {
      throw Exception('An error occurred while cancelling the Customer Event booking');
    }
  }
}
