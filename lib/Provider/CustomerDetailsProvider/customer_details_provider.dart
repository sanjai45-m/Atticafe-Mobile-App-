import 'package:atticafe/UrlConfig/baseurl.dart';
import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../Model/CustomerModel/customer_details_model.dart';
import '../../UrlConfig/jwt.dart';


class GetCustomerdetailsById with ChangeNotifier {
  bool isLoading = false;
  GetCustomerDetails? customerdetailsbyid;

  Future<void> FetchCustomerDetailsById(int Customerid) async {
    isLoading = true;
    notifyListeners();
    final headers = await jwtTokenAuthorise.getHeaders();
    final url = Uri.parse("${Baseurl.Apiurl}api/Customer/GetCustomerById/$Customerid");

    try {
      final response = await http.get(url, headers: headers);
      final data = json.decode(response.body);
      if (response.statusCode == 200) {
        customerdetailsbyid = GetCustomerDetails.fromJson(data['customer']);
        notifyListeners();
      } else {
        throw Exception(data['message'] ?? 'Failed to fetch Customer Details By Id');
      }
    } catch (error) {
      throw Exception('An error occurred while fetching Customer Details By Id');
    } finally {
      isLoading = false;
      notifyListeners();
    }

  }
}
