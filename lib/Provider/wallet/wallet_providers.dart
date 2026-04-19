import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '../../UrlConfig/baseurl.dart';
import '../../UrlConfig/jwt.dart';

class WalletProviders with ChangeNotifier {
  String? customerFirstName;
  String? customerLastName;

  double? walletAmount;
  double? walletTotalAmount;
  bool isLoading = false;
  String? errorMessage;

  Future<void> fetchWalletDetails(int customerId) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final url = Uri.parse('${Baseurl.Apiurl}api/Wallet/GetWalletCardDetails?customerId=$customerId');
      final headers = await jwtTokenAuthorise.getHeaders();

      final response = await http.get(url, headers: headers);

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        customerFirstName = responseData['wallet']['firstName'];
        customerLastName = responseData['wallet']['lastName'];


        walletAmount = double.tryParse(responseData['wallet']['amount'].toString());
        walletTotalAmount = double.tryParse(responseData['wallet']['totalAmount'].toString());
      } else {
        errorMessage = 'Failed to load wallet details';
      }
    } catch (e) {
      errorMessage = 'Error fetching wallet: ${e.toString()}';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}