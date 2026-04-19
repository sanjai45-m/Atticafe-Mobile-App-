import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../Model/QuotePageModel/quote_page_model.dart';
import '../../UrlConfig/baseurl.dart';

class Quotepageprovider with ChangeNotifier {
  bool isLoading = false;
  QuotePageModel? details;
  Future<void> fetchQuote(BuildContext context) async {
    String value= "success";
    isLoading = true;
    notifyListeners();

    const url = '${Baseurl.Apiurl}api/Login/GetWelcomePage';
    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['welcomePage'] != null && data['welcomePage'].isNotEmpty) {
          details = QuotePageModel.fromJson(data['welcomePage']);
        } else {
          details = null;
        }
      } else if (response.statusCode == 401) {
        Navigator.pushNamed(context, '/Login');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
    isLoading = false;
    notifyListeners();
  }
}
