import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import '../../CommonMethods/common_methods.dart';
import '../../Model/EventPageModel/create_event_model.dart';
import '../../Model/FranchiseEnquiryModel/franchise_enquiry_model.dart';
import '../../UrlConfig/baseurl.dart';
import '../../UrlConfig/jwt.dart';

class CreateEventProvider with ChangeNotifier {
  List<CreateEventModel> createevent = [];

  Future<bool> CreateEnquiry(CreateEventModel createeventmodel) async {
    try {
      Uri url = Uri.parse("${Baseurl.Apiurl}api/CustomerEvent/CreateCustomerEvent");
      String jsonBody = json.encode(createeventmodel.toJson());

      final headers = await jwtTokenAuthorise.getHeaders();

      var response = await http.post(
        url,
        body: jsonBody,
        headers: headers,
      );

      if ( response.statusCode == 200) {
        createevent.add(createeventmodel);
        notifyListeners();
        return true;
      } else {
        var errorResponse = json.decode(response.body);
        throw Exception(errorResponse['message'] ?? 'Booking Events failed.');
      }
    } catch (e) {
      throw Exception('An error occurred while booking the events: ${e.toString()}');
    }
  }
}
