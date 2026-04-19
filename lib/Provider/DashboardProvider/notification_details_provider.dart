import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import '../../Model/NotificationModel/notification_details_model.dart';
import '../../UrlConfig/baseurl.dart';
import '../../UrlConfig/jwt.dart';

class GetNotificationByCustomerId with ChangeNotifier {
  List<GetNotificationModel> getnotificationbyid = [];
  bool _isLoading = false;

  bool get isLoading => _isLoading;

  Future<void> FetchNotifcationByCustomerId( int customerId) async {
    try {
      _isLoading = true;
      notifyListeners();
      final headers = await jwtTokenAuthorise.getHeaders();
      final url = Uri.parse("${Baseurl.Apiurl}api/Notification/GetNotificationByCustomerId/$customerId");
      final response = await http.get(url,headers: headers);

      final data = json.decode(response.body);
      if ( response.statusCode == 200) {
        getnotificationbyid = (data['notification'] as List)
            .map((notif) => GetNotificationModel.fromJson(notif))
            .toList();
      } else {
        getnotificationbyid=[];
        throw Exception('Failed to load Notifications for customer ID $customerId');
      }
    } catch (error) {
      getnotificationbyid =[];
      throw Exception('An error occurred while fetching Notifications.');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  void clearNotifications() {
    getnotificationbyid = [];
    notifyListeners();
  }
}