import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import '../../Model/GiftcardModel/giftCard_payment_model.dart';
import '../../UrlConfig/baseurl.dart';
import '../../UrlConfig/jwt.dart';

class GiftcardPaymentProvider with ChangeNotifier {
  List<GiftCardPaymentRequestModel> giftcardpayment = [];

  Future<bool> giftcardPayment(GiftCardPaymentRequestModel createeventmodel) async {
    try {
      Uri url = Uri.parse("${Baseurl.Apiurl}api/GiftCard/GiftCardTransaction");
      String jsonBody = json.encode(createeventmodel.toJson());

      final headers = await jwtTokenAuthorise.getHeaders();

      var response = await http.post(
        url,
        body: jsonBody,
        headers: headers,
      );

      if ( response.statusCode == 200) {
        giftcardpayment.add(createeventmodel);
        notifyListeners();
        return true;
      } else {
        var errorResponse = json.decode(response.body);
        throw Exception(errorResponse['message'] ?? ' failed.');
      }
    } catch (e) {
      throw Exception('An error occurred while : ${e.toString()}');
    }
  }
}
