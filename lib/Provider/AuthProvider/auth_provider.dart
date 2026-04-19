import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../UrlConfig/baseurl.dart';


class AuthProvider with ChangeNotifier {
  bool _isLoading = false;
  bool get isLoading => _isLoading;
  final FlutterSecureStorage secureStorage = FlutterSecureStorage();

  Future<void> loginUser(String userIdentifier, String password) async {
    _isLoading = true;
    notifyListeners();

    final url = Uri.parse('${Baseurl.Apiurl}ATTI-CAFE/login');

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          "userIdentifier": userIdentifier,
          "password": password,
        }),
      );

      if (response.statusCode == 200) {
        final responseBody = json.decode(response.body);
        await secureStorage.write(key: 'jwtToken', value: responseBody['token']);
      } else {
        throw Exception("Failed to login: ${response.statusCode}, ${response.body}");
      }
    } catch (error) {
      throw Exception("An error occurred: $error");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }


  Future<bool> Skipuser() async {
    _isLoading = true;
    notifyListeners();

    final url = Uri.parse('${Baseurl.Apiurl}api/Login/skip');

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},

      );

      if (response.statusCode == 200) {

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

        return true;
      } else {
        return false;
      }
    } catch (error) {
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}