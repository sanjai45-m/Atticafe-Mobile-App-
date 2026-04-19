import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;

class CreateOrderidProvider with ChangeNotifier {
  Future<Map<String, dynamic>?> createOrderId(String keyId, String keySecret, double amount) async {
    try {
      Uri url = Uri.parse("https://api.razorpay.com/v1/orders");

      int amountInPaise = (amount * 100).toInt();

      Map<String, dynamic> body = {
        "amount": amountInPaise,
        "currency": "INR",
      };

      var response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Basic ${base64Encode(utf8.encode('$keyId:$keySecret'))}",
        },
        body: jsonEncode(body),
      );

      if (response.statusCode == 200|| response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Error Creating Order: ${response.body}');
      }
    } catch (e) {
      throw Exception('Exception in createOrderId: $e');
    }
  }
}