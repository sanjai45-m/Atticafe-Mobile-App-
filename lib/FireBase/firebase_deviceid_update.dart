import 'dart:convert';
import 'package:atticafe/CommonMethods/common_methods.dart';
import 'package:atticafe/UrlConfig/baseurl.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class Firebaseif with ChangeNotifier {
  // Base URL for the API

  /// Post Method to update the device ID
  Future<bool> updateDeviceId() async {
    final url = Uri.parse("${Baseurl.Apiurl}Login/updateDeviceId");

    // Request body
    final body = json.encode({
      "customerId": Commonmethod.CustomerId,
      "deviceId": Commonmethod.firetoken,
    });

    try {
      final response = await http.post(
        url,
        body: body,
        headers: {
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        return true;
      } else {
        // Handle error responses
        throw Exception("Error updating Device ID: ${response.body}");
        return false;
      }
    } catch (error) {
      return false;
    }
  }
}
