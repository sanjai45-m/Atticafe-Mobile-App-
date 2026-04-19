import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../Model/GiftcardModel/get_giftcardby_customerid_model.dart';
import '../../UrlConfig/baseurl.dart';
import '../../UrlConfig/jwt.dart';

class GetGiftcardbyCustomerid with ChangeNotifier {
  List<GetGiftCardByCustomeridModel> getgiftcardbycustid = [];
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<void> getGiftcardbyCustomerid(int customerId,{bool filterForWallet = false}) async {
    try {
      _isLoading = true;
      notifyListeners();
      final headers = await jwtTokenAuthorise.getHeaders();
      final url = Uri.parse("${Baseurl.Apiurl}api/GiftCard/GetAllCustomerGiftCard/$customerId");
      final response = await http.get(url,headers: headers);

      final data = json.decode(response.body);
      if (response.statusCode == 200) {
        final giftCardsData = data['giftCards'];
        if (giftCardsData != null && giftCardsData is List) {
          getgiftcardbycustid = giftCardsData
              .map((item) => GetGiftCardByCustomeridModel.fromJson(item))
              .toList();
        } else {
          getgiftcardbycustid = [];
        }
      } else {
        throw Exception('Failed to load Gift card Details By Customer Id $customerId');
      }
    } catch (error) {
      throw Exception('An error occurred while fetching Gift card Details By Customer Id $customerId');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}

