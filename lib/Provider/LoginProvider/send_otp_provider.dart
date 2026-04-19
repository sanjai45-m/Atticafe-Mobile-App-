import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../CommonMethods/common_methods.dart';
import '../../UrlConfig/baseurl.dart';
import '../../toasterr/toasterr/toast_service.dart';

class VerificationProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;


  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;


  Future<bool> postPhoneNumber(String phoneNumber,BuildContext context) async {
    final url = Uri.parse("${Baseurl.Apiurl}api/Login/send-otp");
    print("url : ${url}");
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final payload = {"phoneNumber": phoneNumber};
      print("respon : ${payload}");
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: json.encode(payload),
      );
      print("response : ${response}");
      final values = json.decode(response.body);
      if (response.statusCode == 200) {
        print("response : ${response.statusCode}");
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = values['message'] ?? "Something went wrong.";
        ToastService.showError(context,_errorMessage!);
        return false;
      }
    } catch (e) {
      _errorMessage = "An unexpected error occurred. Please try again.";
      ToastService.showError(context,_errorMessage!);
      return false;
    }
    finally{
      _isLoading = false;
      notifyListeners();
    }
  }
  void resetLoading() {
    _isLoading = false;
    notifyListeners();
  }

}
