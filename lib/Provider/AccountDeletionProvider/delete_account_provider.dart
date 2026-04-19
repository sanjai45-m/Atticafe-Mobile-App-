import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../CommonMethods/common_methods.dart';
import '../../UrlConfig/baseurl.dart';
import '../../UrlConfig/jwt.dart';
import '../../toasterr/toasterr/toast_service.dart';

class DeleteAccountProvider with ChangeNotifier {
  bool isLoading = false;

  Future<bool> deleteAccount(int customerId,BuildContext context) async {
    isLoading = true;
    notifyListeners();

    try {
      Uri url = Uri.parse("${Baseurl.Apiurl}api/Customer/DeleteCustomer/$customerId");

      final headers = await jwtTokenAuthorise.getHeaders();

      var response = await http.post(
        url,
        headers: headers,
      );

      if (response.statusCode == 200) {
        notifyListeners();
        return true;
      } else {
        ToastService.showError(context,'Failed to delete account. Please try again.');
        return false;
      }
    } catch (e) {
      ToastService.showError(context,'An error occurred while deleting the account');
      return false;
    }finally {
      isLoading = false;
      notifyListeners();
    }
  }
}