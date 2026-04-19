import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import '../../CommonMethods/common_methods.dart';
import '../../Model/FranchiseEnquiryModel/franchise_enquiry_model.dart';
import '../../UrlConfig/baseurl.dart';
import '../../UrlConfig/jwt.dart';
import '../../toasterr/toasterr/toast_service.dart';

class CreateFranchiseEnquiry with ChangeNotifier {
  List<FranchiseEnquiryModels> addenquiry = [];

  Future<bool> CreateEnquiry(FranchiseEnquiryModels enquirymodel,BuildContext context) async {
    try {
      Uri url = Uri.parse("${Baseurl.Apiurl}api/Enquiry/CreateEnquiry");
      String jsonBody = json.encode(enquirymodel.toJson());

      final headers = await jwtTokenAuthorise.getHeaders();

      var response = await http.post(
        url,
        body: jsonBody,
        headers: headers,
      );
      var responseBody = json.decode(response.body);

      if ( response.statusCode == 200) {
        addenquiry.add(enquirymodel);
        notifyListeners();
        return true;
      } else {
        return false;
      }
    } catch (e) {
      ToastService.showError(context,'An error occurred while creating the Franchise Enquiry');
      return false;
    }
  }
}
