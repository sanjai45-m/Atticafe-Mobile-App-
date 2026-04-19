import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import '../../CommonMethods/common_methods.dart';
import '../../UrlConfig/baseurl.dart';
import '../../UrlConfig/jwt.dart';
import '../../toasterr/toasterr/toast_service.dart';

class Deletemycartdetails with ChangeNotifier {

  Future<bool> DeleteMyCartDetails(int customerId,int storeId,BuildContext context) async {
    try {
      Uri url = Uri.parse("${Baseurl.Apiurl}api/AddToCart/RemoveCart?customerId=$customerId&storeId=$storeId");
      final headers = await jwtTokenAuthorise.getHeaders();
      var response = await http.post(
        url,
        headers: headers,
      );
      var responseBody = json.decode(response.body);

      if (response.statusCode == 200) {
        ToastService.showSuccess(context,responseBody['message'] ?? 'Products removed successfully.');
        return true;
      } else {
        ToastService.showError(context,
            responseBody['message'] ?? 'Failed to Delete Cart');
        return false;
      }
    } catch (e) {
      ToastService.showError(context,'An error occurred while Deleting');
      return false;
    }
  }
}