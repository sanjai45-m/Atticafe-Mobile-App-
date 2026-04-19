import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import '../../UrlConfig/baseurl.dart';
import '../../UrlConfig/jwt.dart';

class GetNotificationCount with ChangeNotifier {
  int? getnotificationcount;
  bool _isLoading = false;

  bool get isLoading => _isLoading;

  Future<void> FetchNotifcationCount(int customerId) async {
    try {
      _isLoading = true;
      notifyListeners();

      final headers = await jwtTokenAuthorise.getHeaders();
      final url = Uri.parse("${Baseurl.Apiurl}api/Notification/GetUnreadNotification?customerId=$customerId");
      final response = await http.get(url, headers: headers);

      final data = json.decode(response.body);

      if (response.statusCode == 200) {
        getnotificationcount = data['notification']['count'];
      } else {
        throw Exception('Failed to load Notification Count for customer ID $customerId');
      }
    } catch (error) {
      getnotificationcount = 0;
      throw Exception("Error fetching Notification Count for customer ID $customerId: $error");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearNotificationCount() {
    getnotificationcount = 0;
    notifyListeners();
  }
}
