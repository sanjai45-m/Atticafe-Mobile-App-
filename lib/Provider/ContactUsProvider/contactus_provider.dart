import 'dart:convert';

import 'package:flutter/cupertino.dart';

import '../../CommonMethods/common_methods.dart';
import '../../Model/ContactusModel/contactus_model.dart';
import '../../UrlConfig/baseurl.dart';
import '../../UrlConfig/jwt.dart';
import 'package:http/http.dart' as http;

import '../../toasterr/toasterr/toast_service.dart';

class Contactusprovider with ChangeNotifier {
  List<ContactusModel> addcontact = [];

  Future<bool> createContact(ContactusModel contactusmodel,BuildContext context) async {
    try {
      Uri url = Uri.parse("${Baseurl.Apiurl}api/Contact/CreateContact");

      final headers = await jwtTokenAuthorise.getHeaders();

      var request = http.MultipartRequest("POST", url);

      request.headers.addAll(headers);

      request.fields['name'] = contactusmodel.name;
      request.fields['email'] = contactusmodel.email;
      request.fields['message'] = contactusmodel.message;

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        addcontact.add(contactusmodel);
        notifyListeners();
        return true;
      } else {
        var responseBody = json.decode(response.body);
        ToastService.showError(context,responseBody['message'] ?? 'Failed to Create Contact');
        return false;
      }
    } catch (e) {
      ToastService.showError(context,'An error occurred while creating the Contact');
      return false;
    }
  }

}