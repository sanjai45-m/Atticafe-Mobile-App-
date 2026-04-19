import 'dart:convert';
import 'dart:developer';
import 'package:atticafe/CommonMethods/common_methods.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import '../../UrlConfig/baseurl.dart';
import '../../toasterr/toasterr/toast_service.dart';


class VerifyOtpProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  final FlutterSecureStorage secureStorage = FlutterSecureStorage();

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<String> verifyOtp(String phoneNumber, String code, BuildContext context) async {
    final url = Uri.parse("${Baseurl.Apiurl}api/Login/verify-otp");
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      String? deviceToken = Commonmethod.firetoken;
      if (deviceToken == null || deviceToken.isEmpty) {
        deviceToken = await FirebaseMessaging.instance.getToken();
        Commonmethod.firetoken = deviceToken ?? "";

        if (deviceToken == null || deviceToken.isEmpty) {
          _errorMessage = "Failed to get device token";
          throw Exception(_errorMessage!);
        }
      }

      final payload = {"phoneNumber": phoneNumber, "Code": code,"deviceId":deviceToken};
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: json.encode(payload),
      );

      if (response.statusCode == 200) {

        final values = json.decode(response.body);
        if(values['message']=='OTP verified successfully.'){

          String? rawCookies = response.headers['set-cookie'];
          if (rawCookies != null && rawCookies.isNotEmpty) {

            String? authTokenCookie = rawCookies.split(';').firstWhere(
                  (cookie) => cookie.startsWith('AuthToken='),
              orElse: () => '',
            );

            if (authTokenCookie.isNotEmpty) {
              String token = authTokenCookie.split('=').last;
              await secureStorage.write(key: 'jwtToken', value: token);
            }
          }

          int customerId = values['user']['customerId'];
          Commonmethod.CustomerId = customerId.toString();
          await secureStorage.write(key: 'customerID', value: customerId.toString());

          await secureStorage.write(key: 'userName', value:
          "${values['user']['firstname'][0].toUpperCase()}${values['user']['firstname'].substring(1)} "
              "${values['user']['lastname'][0].toUpperCase()}${values['user']['lastname'].substring(1)}");

          await secureStorage.write(key: 'firstname', value: "${values['user']['firstname'][0].toUpperCase()}${values['user']['firstname'].substring(1)} ");

          await secureStorage.write(key: 'email', value:  values['user']['email'] ?? '');
          await secureStorage.write(key: 'mobileNumber', value: values['user']['mobileNumber'].toString() ?? '');
        }
        return "verifyed";
      }
      else if(response.statusCode == 404){
        String? rawCookies = response.headers['set-cookie'];
        if (rawCookies != null && rawCookies.isNotEmpty) {

          String? authTokenCookie = rawCookies.split(';').firstWhere(
                (cookie) => cookie.startsWith('AuthToken='),
            orElse: () => '',
          );

          if (authTokenCookie.isNotEmpty) {
            String token = authTokenCookie.split('=').last;
            await secureStorage.write(key:'jwtToken', value: token);
          }
        }

        return response.statusCode.toString();
      }
      else {
        final values = json.decode(response.body);
        _errorMessage = values['message'] ?? "Failed to verify OTP.";
        await secureStorage.deleteAll();
        return _errorMessage ?? "Failed to verify OTP.";
      }
    } catch (e) {
      _errorMessage = "An error occurred";
      ToastService.showError(context,_errorMessage!);
      await secureStorage.deleteAll();
      return "error";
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
